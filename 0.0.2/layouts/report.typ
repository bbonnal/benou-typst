// Report layout — backward-compatible refactor of the original benou.typ

#import "../utils/colors.typ": set-accent
#import "../utils/typography.typ": font-sans, font-mono
#import "../utils/watermark.typ": draft-watermark
#import "../utils/versioning.typ": git-stamp, git-info, has-git, resolve-date, provenance-keywords
#import "../utils/docid.typ": format-doc-id
#import "../components/figures.typ": subfig-cell

#let default-logo = read("../assets/logo.pdf", encoding: none)

#let report(
  // Document metadata
  doc-type: "Technical Report",
  title: none,
  author: none,
  date: auto,                        // auto → git commit date (via benou) or today

  // Document ID components
  code: "BENOU",
  uid: none,                         // short random slug, baked by `benou new`
  year: none,
  revision: none,

  // Flags and options
  draft: false,
  confidential: false,
  not-for-publication: false,
  deprecated: none,
  superseded: none,
  disclaimer: false,                 // true → built-in notice; or pass your own content
  no-disclaimer: none,               // legacy: disclaimers are opt-in now, this only forces off
  no-title-date: false,
  short: false,

  // Logos
  logo: default-logo,
  sub-logo: none,

  // New in 0.0.2
  accent: black,
  equation-numbering: "(1)",
  heading-numbering: none,           // e.g. "1.1" for numbered sections
  lang: "en",

  // Front matter
  illustration: none,
  introduction: none,
  toc: false,
  toc-depth: 3,
  revision-history: (),

  // Back matter
  bibliography-file: none,
  bibliography-style: "ieee",

  // Git traceability
  show-git: auto,

  // Content
  body
) = {
  let date = resolve-date(date)
  // Default (auto): always render the footer stamp, so a build with no git
  // provenance still shows a visible placeholder instead of silently nothing.
  // `show-git: false` opts out entirely.
  let show-git-stamp = if show-git == auto { true } else { show-git }
  // The disclaimer is opt-in: `disclaimer: true` prints the built-in notice,
  // any content value replaces its wording. `no-disclaimer: true` predates the
  // flip and is honoured as a force-off so older documents still compile.
  let show-disclaimer = if no-disclaimer == true { false } else { disclaimer not in (false, none) }
  let the-doc-id = format-doc-id(code: code, uid: uid, year: year, date: date, doc-type: doc-type, revision: revision)

  set document(
    title: if title != none { title } else { doc-type },
    author: if type(author) == str { (author,) } else { () },
    keywords: provenance-keywords(doc-id: the-doc-id),
  )

  let watermark-content = if draft { draft-watermark("DRAFT") } else if confidential { draft-watermark("CONFIDENTIAL") }

  set page(
    paper: "a4",
    margin: (left: 1in, right: 1in, top: 1in, bottom: 1in),
    background: watermark-content,
    header: context {
      let page-num = counter(page).get().first()
      if page-num > 1 and not short {
        // Running header shows the current top-level section: the last
        // level-1 heading that starts on or before this page. Querying "the
        // last heading before here()" instead put the *previous* section's
        // title on the page where the next section opens (e.g. "Contents"
        // bled onto the first body page).
        let here-page = here().page()
        let secs = query(heading.where(level: 1)).filter(h => h.location().page() <= here-page)
        grid(
          columns: (1fr, auto),
          align: (left, right),
          if secs.len() > 0 { secs.last().body },
          if the-doc-id != none { the-doc-id },
        )
        line(length: 100%, stroke: 0.5pt)
      }
    },
    footer: context {
      let page-num = counter(page).get().first()
      let total-pages = counter(page).final().first()
      if page-num > 1 and not short {
        line(length: 100%, stroke: 0.5pt)
        grid(
          columns: (1fr, auto, 1fr),
          align: (left, center, right),
          // Build stamp only. No copyright line and no author: these documents
          // ship with their source, which is where authorship and licensing
          // already live — the footer just says which build you are reading.
          if show-git-stamp { git-stamp() },
          if not-for-publication {
            text(weight: "bold")[Not For Publication]
          },
          [#page-num / #total-pages]
        )
      }
    }
  )

  set text(font: font-sans, size: 11pt, lang: lang)
  set par(justify: true)
  set math.equation(numbering: equation-numbering)
  set heading(numbering: heading-numbering)

  // Body sections open on a fresh page. Front-matter headings (Revision
  // History, Introduction, Table of Contents) are marked `outlined: false`
  // and place their own weak break, so they must not break again here —
  // a second break inside their page left a blank page before each.
  show heading.where(level: 1): it => {
    if it.outlined { pagebreak(weak: true) }
    set text(size: 16pt, weight: "bold")
    block(spacing: 1.5em, it)
  }

  show heading.where(level: 2): it => {
    set text(size: 14pt, weight: "bold")
    block(above: 1.2em, below: 0.8em, it)
  }

  // fig-grid cells: "(a) caption" under the panel instead of a full figure line
  show figure.where(kind: "subfigure"): it => subfig-cell(it)

  // Subfigure references: a labelled grid cell — [#subfig(..) <fig:x-a>] —
  // referenced with @fig:x-a renders "Figure N(a)" (parent number + letter).
  show ref: it => {
    let el = it.element
    if el != none and el.func() == figure and el.kind == "subfigure" {
      let parent = numbering("1", ..counter(figure.where(kind: image)).at(el.location()))
      let sub = numbering(el.numbering, ..counter(figure.where(kind: "subfigure")).at(el.location()))
      link(el.location())[Figure #parent#sub]
    } else {
      it
    }
  }

  // Title page
  if not short {
    page(header: none, footer: none)[
      #set align(right)
      #v(2em)

      #context {
        place(
          top + left,
          dy: 4em,
          if logo != none { image(logo, height: 3em) }
        )

        if sub-logo != none {
          place(top + left, dx: 1em, dy: 8em, sub-logo)
        }
      }

      #line(length: 100%)
      #v(1em)

      #if the-doc-id != none {
        text(the-doc-id)
        v(1em)
      }

      #text(size: 20pt, weight: "bold", doc-type)
      #v(1em)

      #line(length: 100%)
      #v(1em)

      #if title != none {
        text(size: 20pt, weight: "bold", title)
        v(1em)
        line(length: 100%)
        v(1em)
      }

      #if not no-title-date {
        date.display("[day]/[month]/[year]")
        linebreak()
      }

      #if author != none {
        text([by #author])
        v(1em)
      }

      #if illustration != none {
        v(1fr)
        align(center, illustration)
        v(1fr)
      }

      #if deprecated != none {
        text(fill: red, weight: "bold")[
          THIS DOCUMENT IS DEPRECATED#if type(deprecated) == str [ SINCE #deprecated]. FOR REFERENCE ONLY.
        ]
        v(0.5em)
      }

      #if superseded != none {
        text(fill: red, weight: "bold")[
          THIS DOCUMENT IS SUPERSEDED#if type(superseded) == str [ BY #superseded]. FOR REFERENCE ONLY.
        ]
        v(0.5em)
      }

      #if not-for-publication {
        place(
          center + horizon,
          dy: 30%,
          block(
            width: 80%,
            align(center)[
              #text(size: 14pt, weight: "bold")[
                Important notice:\
                this document is for internal use only and is not intended for distribution to the public.
              ]
            ]
          )
        )
      }
    ]
  } else {
    set align(right)
    v(2em)
    line(length: 100%)
    v(1em)
    if the-doc-id != none {
      text(the-doc-id)
      v(1em)
    }
    text(size: 20pt, weight: "bold", doc-type)
    v(1em)
    line(length: 100%)
    v(1em)
    if title != none {
      text(size: 20pt, weight: "bold", title)
      v(1em)
      line(length: 100%)
      v(1em)
    }
    if not no-title-date {
      date.display("[day]/[month]/[year]")
      linebreak()
    }
    if author != none {
      text([by #author])
      v(1em)
    }
    v(1.5em)
    set align(left)
  }

  set-accent(accent)

  // Front matter (non-short only). Each section opens on its own page with a
  // weak break and carries the normal running header/footer; the headings are
  // `outlined: false` so they stay out of the table of contents without also
  // dropping their page furniture.
  if not short {
    if revision-history.len() > 0 or (show-git-stamp and has-git) {
      pagebreak(weak: true)
      heading(outlined: false, numbering: none)[Revision History]
      v(1em)
      table(
        columns: (auto, auto, auto, 1fr),
        stroke: 0.5pt + luma(180),
        inset: 8pt,
        fill: (_, y) => if y == 0 { luma(240) },
        table.header(
          [*Rev.*], [*Date*], [*Author*], [*Description*],
        ),
        ..revision-history.map(entry => (
          entry.at("rev", default: ""),
          entry.at("date", default: ""),
          entry.at("author", default: ""),
          entry.at("description", default: []),
        )).flatten(),
        // A "Build" row only when there is a real commit to cite; the footer
        // carries the placeholder for provenance-less builds.
        ..if show-git-stamp and has-git {(
          text(style: "italic")[Build],
          text(style: "italic", if git-info.date != none { git-info.date } else { [—] }),
          text(style: "italic")[—],
          text(style: "italic", font: font-mono, {
            let h = git-info.short
            if git-info.dirty { h + "*" } else { h }
            if git-info.branch != none { [ (#git-info.branch)] }
            if git-info.tag != none { [ #git-info.tag] }
          }),
        )} else {()}
      )
    }

    if introduction != none {
      pagebreak(weak: true)
      heading(outlined: false, numbering: none)[Introduction]
      v(1em)
      introduction
    }

    if toc {
      pagebreak(weak: true)
      heading(outlined: false, numbering: none)[Table of Contents]
      v(1em)
      // `title: none`: the section heading above is the title. The outline's
      // own default title would add a second "Contents" heading — the source
      // of the stray page and the wrong running header on the next page.
      outline(title: none, indent: 1.5em, depth: toc-depth)
    }
  }

  body

  if not short and bibliography-file != none {
    pagebreak(weak: true)
    bibliography(bibliography-file, style: bibliography-style)
  }

  if show-disclaimer and not short {
    pagebreak()
    v(1fr)

    block(
      width: 100%,
      align(center)[
        #text(weight: "bold", size: 12pt)[DISCLAIMER]

        #v(1em)

        #set text(size: 9pt)
        #set par(justify: true)

        #if disclaimer == true [
          The views, opinions and recommendations in this document are those of
          its authors and do not necessarily reflect the position of any
          organisation or project they are associated with.

          It describes the authors' understanding at the time of the build
          referenced in the footer. Content may be incomplete or superseded, and
          may change without notice.

          Nothing here is professional advice, and no one is obliged to act on
          the opinions, estimates or findings it contains.
        ] else {
          disclaimer
        }
      ]
    )
  }
}

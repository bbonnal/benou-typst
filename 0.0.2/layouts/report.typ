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
  doc-id: none,
  code: "BENOU",
  sequence: none,
  year: none,
  revision: none,

  // Flags and options
  draft: false,
  confidential: false,
  not-for-publication: false,
  deprecated: none,
  superseded: none,
  no-disclaimer: false,
  no-title-date: false,
  short: false,

  // Logos
  logo: default-logo,
  sub-logo: none,

  // New in 0.0.2
  accent: black,
  company: "Benou",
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
  let show-git-stamp = if show-git == auto { has-git } else { show-git }
  let the-doc-id = format-doc-id(doc-id: doc-id, code: code, sequence: sequence, year: year, date: date, doc-type: doc-type, revision: revision)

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
        grid(
          columns: (1fr, auto),
          align: (left, right),
          {
            let headings = query(selector(heading).before(here()))
            if headings.len() > 0 {
              headings.last().body
            }
          },
          if the-doc-id != none { the-doc-id }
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
          {
            if no-disclaimer {
              date.display("[day]/[month]/[year]")
            } else {
              [© #date.year() #company]
            }
            if show-git-stamp {
              linebreak()
              git-stamp()
            }
          },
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

  show heading.where(level: 1): it => {
    pagebreak(weak: true)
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

  // Front matter (non-short only)
  if not short {
    if revision-history.len() > 0 or show-git-stamp {
      page(header: none, footer: none)[
        #heading(outlined: false, numbering: none)[Revision History]
        #v(1em)
        #table(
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
          ..if show-git-stamp {(
            text(style: "italic")[Build],
            text(style: "italic", if git-info.date != none { git-info.date } else { [—] }),
            text(style: "italic")[—],
            text(style: "italic", font: font-mono, {
              if git-info.short != none {
                let h = git-info.short
                if git-info.dirty { h + "*" } else { h }
              } else { "untracked" }
              if git-info.branch != none { [ (#git-info.branch)] }
              if git-info.tag != none { [ #git-info.tag] }
            }),
          )} else {()}
        )
      ]
    }

    if introduction != none {
      page(header: none, footer: none)[
        #heading(outlined: false, numbering: none)[Introduction]
        #v(1em)
        #set par(justify: true)
        #introduction
      ]
    }

    if toc {
      page(header: none, footer: none)[
        #heading(outlined: false, numbering: none)[Table of Contents]
        #v(1em)
        #outline(indent: 1.5em, depth: toc-depth)
      ]
    }
  }

  body

  if not short and bibliography-file != none {
    pagebreak(weak: true)
    bibliography(bibliography-file, style: bibliography-style)
  }

  if not no-disclaimer and not short {
    pagebreak()
    v(1fr)

    block(
      width: 100%,
      align(center)[
        #text(weight: "bold", size: 12pt)[DISCLAIMER]

        #v(1em)

        #set text(size: 9pt)
        #set par(justify: true)

        This document is the property of the author.

        The author takes great care when presenting information in its documents but cannot guarantee that published content is accurate, up-to-date, reliable, or complete.

        The author reserves the right to modify or erase content in this document without prior notice and at any time.

        No license, express or implied, to any intellectual property right is granted by this document.

        The information contained in these documents is confidential, privileged and only for the information of the intended recipient and may not be used, published or redistributed without the prior written consent of the author.

        The author cannot be held liable for the use of and reliance of the opinions, estimates, forecasts and findings in these documents.

        #v(1em)

        © #date.year() #company -- Some rights reserved
      ]
    )
  }
}

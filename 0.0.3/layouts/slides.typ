// Presentation / slide deck layout

#import "../utils/branding.typ": default-logo
#import "../utils/colors.typ": accent-palette, get-accent, set-accent
#import "../utils/document.typ": doc-identity, doc-meta
#import "../utils/theme.typ": ground, ink, rule, styles
#import "../utils/typography.typ": font-sans
#import "../utils/versioning.typ": git-stamp
#import "../components/figures.typ": figure-rules

#let st = styles.slides
#let _benou-notes = state("benou-notes", false)

// The head of a content slide: title, then a rule in the deck's accent. Shared
// by `slide`, `two-col-slide` and `grid-slide`, which used to carry three
// verbatim copies of it; `image-slide` wants the title without the rule.
#let _slide-head(title, underline: true) = {
  if title == none { return }
  context {
    text(size: st.slide-title, weight: "bold", title)
    v(0.3em)
    if underline {
      line(length: 100%, stroke: rule.bold + get-accent())
      v(0.5em)
    }
  }
}

// The full-bleed accent panel used by both the opening title slide and any
// mid-deck `title-slide`. `gap` separates the subtitle from what follows and is
// emitted only when there is something below it to separate.
#let _title-panel(
  title: none,
  subtitle: none,
  author: none,
  event: none,
  date: none,
  logo: none,
  gap: 1em,
) = align(center + horizon, block(inset: 2cm, {
  set text(fill: white)

  if logo != none {
    align(right, image(logo, height: 2em))
    v(1em)
  }

  text(size: st.title, weight: "bold", if title != none { title } else { "" })

  if subtitle != none {
    v(0.5em)
    text(size: st.subtitle, subtitle)
  }

  if author != none or event != none or date != none {
    v(gap)
  }
  if author != none { text(size: st.author, author) }
  if event != none {
    linebreak()
    text(size: st.caption, event)
  }
  if date != none {
    v(0.5em)
    text(size: st.caption, date)
  }
}))

// The section divider panel: one line of white on a full-bleed accent page.
//
// The two callers differ by their inset, and the difference is load-bearing: a
// `= Heading` divider is padded 2cm so a long title wraps inside the page,
// while `#section-slide(..)` has always let its title run the full width. Not
// unified — collapsing them would silently rewrap existing decks.
#let _section-panel(title, inset: 2cm) = align(center + horizon, block(inset: inset, {
  set text(fill: white)
  text(size: st.section, weight: "bold", title)
}))

#let slides(
  title: none,
  subtitle: none,
  author: none,
  date: auto,                        // auto → git commit date (via benou) or today
  event: none,
  aspect-ratio: "16-9",
  logo: default-logo,
  accent: black,
  notes: false,
  lang: "en",
  show-git: auto,
  // Document ID — frozen at creation in .benou-id (`id: toml(".benou-id")`);
  // the loose fields below are the older spelling of the same thing.
  id: none,
  code: none,
  uid: none,
  year: none,
  revision: none,
  body,
) = {
  let doc = doc-identity(
    id, code: code, uid: uid, year: year, revision: revision,
    date: date, default-type: "Presentation", show-git: show-git,
  )
  let date = doc.date
  let the-doc-id = doc.id
  let show-git-stamp = doc.show-git
  let pal = accent-palette(accent)

  set document(..doc-meta(
    title: if title != none { title } else { "Presentation" },
    author: author,
    doc-id: the-doc-id,
  ))

  let page-width = st.width
  let page-height = st.height.at(aspect-ratio, default: st.height.at("16-9"))

  let content-footer = context {
    let page-num = counter(page).get().first()
    let total = counter(page).final().first()
    if page-num > 1 {
      set text(size: st.footer, fill: ink.muted)
      line(length: 100%, stroke: rule.base + pal.base)
      v(0.3em, weak: true)
      grid(
        columns: (1fr, auto, 1fr),
        align: (left, center, right),
        { if the-doc-id != none { the-doc-id; [ | ] }; date.display("[month repr:long] [year]") },
        if show-git-stamp { git-stamp(size: st.stamp, color: ink.dim) },
        [#page-num / #total],
      )
    }
  }

  set page(
    width: page-width,
    height: page-height,
    margin: st.margin,
    header: none,
    footer: content-footer,
    footer-descent: 0pt,
  )

  set text(font: font-sans, size: st.body, lang: lang)
  set par(justify: false, leading: 0.7em)

  show: figure-rules

  // Section divider slides: level-1 headings
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    set page(
      header: none,
      footer: none,
      fill: pal.base,
      margin: 0pt,
    )
    _section-panel(it.body)
  }

  // Content slide titles: level-2 headings
  show heading.where(level: 2): it => {
    pagebreak(weak: true)
    block(width: 100%, inset: (bottom: 0.3em), {
      text(size: st.slide-title, weight: "bold", fill: pal.dark, it.body)
      v(0.2em)
      line(length: 100%, stroke: rule.bold + pal.base)
    })
    v(0.5em)
  }

  show heading.where(level: 3): it => {
    v(0.5em)
    text(size: st.h3, weight: "bold", fill: pal.dark, it.body)
    v(0.3em)
  }

  // Bullet styling
  set list(marker: (
    text(fill: pal.base, sym.circle.filled),
    text(fill: pal.light, sym.circle.filled),
    text(fill: ink.quiet, sym.dash),
  ))

  // === Title slide ===
  set page(fill: pal.base, margin: 0pt, header: none, footer: none)
  _title-panel(
    title: title,
    subtitle: subtitle,
    author: author,
    event: event,
    date: date.display("[month repr:long] [day], [year]"),
    logo: logo,
    gap: 2em,
  )

  // Reset to content slide styling
  set page(
    fill: white,
    margin: st.margin,
    header: none,
    footer: content-footer,
    footer-descent: 0pt,
  )

  _benou-notes.update(notes)
  set-accent(accent)
  body
}

// Explicit slide helper
#let slide(title: none, background: none, body) = {
  pagebreak(weak: true)
  if background != none {
    place(top + left, dx: -1.5cm, dy: -1.8cm, image(background, width: 100% + 3cm, height: 100% + 3.0cm))
  }
  _slide-head(title)
  body
}

// Additional title slide mid-deck
#let title-slide(
  title: none,
  subtitle: none,
  author: none,
  accent: auto,
) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)
  pagebreak(weak: true)
  set page(fill: pal.base, margin: 0pt, header: none, footer: none)
  _title-panel(title: title, subtitle: subtitle, author: author)
}

// Section divider slide
#let section-slide(title, accent: auto) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)
  pagebreak(weak: true)
  set page(fill: pal.base, margin: 0pt, header: none, footer: none)
  _section-panel(title, inset: 0pt)
}

// Two-column slide
#let two-col-slide(title: none, left, right, ratio: (1fr, 1fr)) = {
  pagebreak(weak: true)
  _slide-head(title)
  grid(
    columns: ratio,
    column-gutter: 1em,
    left,
    right,
  )
}

// Image slide
#let image-slide(img, caption: none, title: none) = {
  pagebreak(weak: true)
  _slide-head(title, underline: false)
  align(center + horizon, img)
  if caption != none {
    v(0.3em)
    align(center, text(size: st.caption, fill: ink.soft, caption))
  }
}

// Quote slide
#let quote-slide(quote, attribution: none, accent: auto) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)
  pagebreak(weak: true)
  align(center + horizon, block(width: 80%, {
    text(size: st.quote, style: "italic", fill: pal.dark, quote)
    if attribution != none {
      v(0.8em)
      align(right, text(size: st.author, fill: ink.muted, [--- #attribution]))
    }
  }))
}

// Grid slide — 2x2, 3-col, etc.
#let grid-slide(title: none, columns: 2, ..cells) = {
  pagebreak(weak: true)
  _slide-head(title)
  grid(
    columns: (1fr,) * columns,
    column-gutter: 1em,
    row-gutter: 1em,
    ..cells.pos(),
  )
}

// Emphasis box for key points on slides
#let highlight-box(body, title: none) = context {
  let accent = get-accent()
  let pal = accent-palette(accent)
  block(
    width: 100%,
    fill: pal.tint,
    stroke: (left: rule.edge + pal.base),
    radius: 3pt,
    inset: 12pt,
    {
      if title != none {
        text(weight: "bold", fill: pal.dark, title)
        v(0.3em)
      }
      body
    },
  )
}

// Speaker note — visible only when notes: true on the slides layout
#let speaker-note(body) = context {
  if _benou-notes.get() {
    v(1fr)
    block(
      width: 100%,
      fill: ground.tint,
      stroke: (top: rule.base + ink.hair),
      inset: 8pt,
      text(size: st.footer, fill: ink.soft, body),
    )
  }
}

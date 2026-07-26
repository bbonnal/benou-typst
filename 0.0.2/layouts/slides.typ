// Presentation / slide deck layout

#import "../utils/colors.typ": accent-palette, set-accent, get-accent
#import "../utils/typography.typ": font-sans
#import "../utils/versioning.typ": git-stamp, has-git, resolve-date, provenance-keywords
#import "../utils/docid.typ": format-doc-id, resolve-identity

#let default-logo = read("../assets/logo.pdf", encoding: none)
#let _benou-notes = state("benou-notes", false)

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
  let date = resolve-date(date)
  let show-git-stamp = if show-git == auto { has-git } else { show-git }
  let ident = resolve-identity(id, code: code, uid: uid, year: year, default-type: "Presentation")
  let the-doc-id = format-doc-id(
    code: ident.code, uid: ident.uid, year: ident.year, date: date,
    doc-type: ident.doc-type, abbrev: ident.abbrev, revision: revision,
  )
  let pal = accent-palette(accent)

  set document(
    title: if title != none { title } else { "Presentation" },
    author: if type(author) == str { (author,) } else { () },
    keywords: provenance-keywords(doc-id: the-doc-id),
  )

  let page-width = 254mm
  let page-height = if aspect-ratio == "4-3" { 190.5mm } else { 142.9mm }

  let content-footer = context {
    let page-num = counter(page).get().first()
    let total = counter(page).final().first()
    if page-num > 1 {
      set text(size: 8pt, fill: luma(120))
      line(length: 100%, stroke: 0.5pt + pal.base)
      v(0.3em, weak: true)
      grid(
        columns: (1fr, auto, 1fr),
        align: (left, center, right),
        { if the-doc-id != none { the-doc-id; [ | ] }; date.display("[month repr:long] [year]") },
        if show-git-stamp { git-stamp(size: 7pt, color: luma(140)) },
        [#page-num / #total],
      )
    }
  }

  set page(
    width: page-width,
    height: page-height,
    margin: (left: 1.5cm, right: 1.5cm, top: 1.8cm, bottom: 1.2cm),
    header: none,
    footer: content-footer,
    footer-descent: 0pt,
  )

  set text(font: font-sans, size: 18pt, lang: lang)
  set par(justify: false, leading: 0.7em)

  // Section divider slides: level-1 headings
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    set page(
      header: none,
      footer: none,
      fill: pal.base,
      margin: 0pt,
    )
    align(center + horizon,
      block(inset: 2cm, {
        set text(fill: white)
        text(size: 32pt, weight: "bold", it.body)
      })
    )
  }

  // Content slide titles: level-2 headings
  show heading.where(level: 2): it => {
    pagebreak(weak: true)
    block(width: 100%, inset: (bottom: 0.3em), {
      text(size: 22pt, weight: "bold", fill: pal.dark, it.body)
      v(0.2em)
      line(length: 100%, stroke: 1pt + pal.base)
    })
    v(0.5em)
  }

  show heading.where(level: 3): it => {
    v(0.5em)
    text(size: 18pt, weight: "bold", fill: pal.dark, it.body)
    v(0.3em)
  }

  // Bullet styling
  set list(marker: (
    text(fill: pal.base, sym.circle.filled),
    text(fill: pal.light, sym.circle.filled),
    text(fill: luma(160), sym.dash),
  ))

  // === Title slide ===
  set page(fill: pal.base, margin: 0pt, header: none, footer: none)
  {
    align(center + horizon, block(inset: 2cm, {
      set text(fill: white)

      if logo != none {
        align(right, image(logo, height: 2em))
        v(1em)
      }

      text(size: 36pt, weight: "bold", if title != none { title } else { "" })

      if subtitle != none {
        v(0.5em)
        text(size: 22pt, subtitle)
      }

      v(2em)

      if author != none {
        text(size: 16pt, author)
      }
      if event != none {
        linebreak()
        text(size: 14pt, event)
      }
      v(0.5em)
      text(size: 14pt, date.display("[month repr:long] [day], [year]"))
    }))
  }

  // Reset to content slide styling
  set page(
    fill: white,
    margin: (left: 1.5cm, right: 1.5cm, top: 1.8cm, bottom: 1.2cm),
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
  if title != none {
    context {
      let accent = get-accent()
      text(size: 22pt, weight: "bold", title)
      v(0.3em)
      line(length: 100%, stroke: 1pt + accent)
      v(0.5em)
    }
  }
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
  align(center + horizon, block(inset: 2cm, {
    set text(fill: white)
    if title != none { text(size: 36pt, weight: "bold", title) }
    if subtitle != none {
      v(0.5em)
      text(size: 22pt, subtitle)
    }
    if author != none {
      v(1em)
      text(size: 16pt, author)
    }
  }))
}

// Section divider slide
#let section-slide(title, accent: auto) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)
  pagebreak(weak: true)
  set page(fill: pal.base, margin: 0pt, header: none, footer: none)
  align(center + horizon,
    text(size: 32pt, weight: "bold", fill: white, title))
}

// Two-column slide
#let two-col-slide(title: none, left, right, ratio: (1fr, 1fr)) = {
  pagebreak(weak: true)
  if title != none {
    context {
      let accent = get-accent()
      text(size: 22pt, weight: "bold", title)
      v(0.3em)
      line(length: 100%, stroke: 1pt + accent)
      v(0.5em)
    }
  }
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
  if title != none {
    text(size: 22pt, weight: "bold", title)
    v(0.3em)
  }
  align(center + horizon, img)
  if caption != none {
    v(0.3em)
    align(center, text(size: 14pt, fill: luma(100), caption))
  }
}

// Quote slide
#let quote-slide(quote, attribution: none, accent: auto) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)
  pagebreak(weak: true)
  align(center + horizon, block(width: 80%, {
    text(size: 24pt, style: "italic", fill: pal.dark, quote)
    if attribution != none {
      v(0.8em)
      align(right, text(size: 16pt, fill: luma(120), [--- #attribution]))
    }
  }))
}

// Grid slide — 2x2, 3-col, etc.
#let grid-slide(title: none, columns: 2, ..cells) = {
  pagebreak(weak: true)
  if title != none {
    context {
      let accent = get-accent()
      text(size: 22pt, weight: "bold", title)
      v(0.3em)
      line(length: 100%, stroke: 1pt + accent)
      v(0.5em)
    }
  }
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
    stroke: (left: 3pt + pal.base),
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
      fill: luma(245),
      stroke: (top: 0.5pt + luma(200)),
      inset: 8pt,
      text(size: 8pt, fill: luma(100), body),
    )
  }
}

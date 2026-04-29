// Presentation / slide deck layout

#import "../utils/colors.typ": accent-palette
#import "../utils/typography.typ": font-sans

#let default-logo = read("../assets/logo.pdf", encoding: none)

#let slides(
  title: none,
  subtitle: none,
  author: none,
  date: datetime.today(),
  event: none,
  aspect-ratio: "16-9",
  logo: default-logo,
  accent: rgb("#2C5AA0"),
  company: "Benou",
  lang: "en",
  body,
) = {
  let pal = accent-palette(accent)

  let page-width = 254mm
  let page-height = if aspect-ratio == "4-3" { 190.5mm } else { 142.9mm }

  set page(
    width: page-width,
    height: page-height,
    margin: (left: 1.5cm, right: 1.5cm, top: 1.8cm, bottom: 1.2cm),
    header: none,
    footer: context {
      let page-num = counter(page).get().first()
      let total = counter(page).final().first()
      if page-num > 1 {
        line(length: 100%, stroke: 0.5pt + pal.base)
        v(0.2em)
        grid(
          columns: (1fr, 1fr),
          align: (left, right),
          text(size: 8pt, fill: luma(120), date.display("[month repr:long] [year]")),
          text(size: 8pt, fill: luma(120))[#page-num / #total],
        )
      }
    },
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
    header: context {
      let page-num = counter(page).get().first()
      if page-num > 1 {
        // Accent bar at top
        place(top + left, dx: -1.5cm, dy: -1.8cm,
          block(width: page-width, height: 4mm, fill: pal.base))
      }
    },
    footer: context {
      let page-num = counter(page).get().first()
      let total = counter(page).final().first()
      if page-num > 1 {
        line(length: 100%, stroke: 0.5pt + pal.base)
        v(0.2em)
        grid(
          columns: (1fr, 1fr),
          align: (left, right),
          text(size: 8pt, fill: luma(120), date.display("[month repr:long] [year]")),
          text(size: 8pt, fill: luma(120))[#page-num / #total],
        )
      }
    },
  )

  body
}

// Explicit slide helper
#let slide(title: none, body) = {
  pagebreak(weak: true)
  if title != none {
    text(size: 22pt, weight: "bold", title)
    v(0.3em)
    line(length: 100%, stroke: 1pt + rgb("#2C5AA0"))
    v(0.5em)
  }
  body
}

// Additional title slide mid-deck
#let title-slide(
  title: none,
  subtitle: none,
  author: none,
  accent: rgb("#2C5AA0"),
) = {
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
#let section-slide(title, accent: rgb("#2C5AA0")) = {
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
    text(size: 22pt, weight: "bold", title)
    v(0.3em)
    line(length: 100%, stroke: 1pt + rgb("#2C5AA0"))
    v(0.5em)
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
#let quote-slide(quote, attribution: none, accent: rgb("#2C5AA0")) = {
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

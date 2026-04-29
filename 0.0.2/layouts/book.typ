// Book layout — multi-chapter document, clean black & white

#import "../utils/typography.typ": font-serif, font-sans

#let default-logo = read("../assets/logo.pdf", encoding: none)

#let _is-odd(n) = calc.rem(n, 2) == 1

#let book(
  title: none,
  subtitle: none,
  author: none,
  date: datetime.today(),
  publisher: none,
  isbn: none,
  edition: none,
  dedication: none,
  paper: "a4",
  two-sided: true,
  toc: true,
  toc-depth: 3,
  logo: default-logo,
  company: "Benou",
  draft: false,
  bibliography-file: none,
  bibliography-style: "chicago-author-date",
  equation-numbering: "(1)",
  lang: "en",
  body,
) = {
  set document(
    title: if title != none and type(title) == str { title } else { "" },
    author: if author != none and type(author) == str { (author,) }
            else if type(author) == array { author }
            else { () },
  )

  let inner-margin = if two-sided { 1.2in } else { 1in }
  let outer-margin = if two-sided { 0.8in } else { 1in }

  let watermark-bg = if draft {
    place(center + horizon,
      text(size: 72pt, fill: rgb(0, 0, 0, 8), weight: "bold",
        rotate(45deg, "DRAFT")))
  }

  set page(
    paper: paper,
    margin: if two-sided {
      (inside: inner-margin, outside: outer-margin, top: 1in, bottom: 1in)
    } else {
      (left: 1in, right: 1in, top: 1in, bottom: 1in)
    },
    background: watermark-bg,
    header: context {
      let page-num = counter(page).get().first()
      if page-num > 1 {
        let headings = query(selector(heading.where(level: 1)).before(here()))
        let sections = query(selector(heading.where(level: 2)).before(here()))
        let chapter-title = if headings.len() > 0 { headings.last().body } else { none }
        let section-title = if sections.len() > 0 { sections.last().body } else { none }

        if two-sided and not _is-odd(page-num) {
          if chapter-title != none {
            text(size: 9pt, style: "italic", fill: luma(100), chapter-title)
          }
        } else {
          let t = if section-title != none { section-title } else { chapter-title }
          if t != none {
            align(right, text(size: 9pt, style: "italic", fill: luma(100), t))
          }
        }
        v(0.3em)
        line(length: 100%, stroke: 0.3pt + luma(180))
      }
    },
    footer: context {
      let page-num = counter(page).get().first()
      if two-sided {
        if _is-odd(page-num) {
          align(right, text(size: 9pt, str(page-num)))
        } else {
          align(left, text(size: 9pt, str(page-num)))
        }
      } else {
        align(center, text(size: 9pt, str(page-num)))
      }
    },
  )

  set text(font: font-serif, size: 11pt, lang: lang)
  set par(justify: true, leading: 0.7em, first-line-indent: (amount: 1.5em, all: true))
  set math.equation(numbering: equation-numbering)

  show heading: set text(font: font-sans)

  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    context {
      if two-sided and not _is-odd(counter(page).get().first()) {
        pagebreak()
      }
    }
    v(3cm)
    set par(first-line-indent: 0pt)
    text(size: 13pt, weight: "regular")[Chapter #counter(heading).display()]
    v(0.5em)
    line(length: 100%, stroke: 0.8pt)
    v(0.5em)
    text(size: 24pt, weight: "bold", it.body)
    v(2cm)
  }

  show heading.where(level: 2): it => {
    v(1.5em)
    set text(size: 16pt, weight: "bold")
    block(spacing: 0.8em, it)
  }

  show heading.where(level: 3): it => {
    v(1em)
    set text(size: 13pt, weight: "bold")
    block(spacing: 0.6em, it)
  }

  set heading(numbering: "1.1.1")

  // === FRONT MATTER ===

  // Half-title page
  set page(header: none, footer: none)
  counter(page).update(1)
  {
    set par(first-line-indent: 0pt)
    v(1fr)
    align(center, text(size: 20pt, title))
    v(2fr)
  }

  // Title page
  pagebreak()
  {
    set par(first-line-indent: 0pt)
    v(2cm)
    if logo != none {
      align(center, image(logo, height: 3em))
      v(1cm)
    }
    align(center)[
      #text(size: 28pt, weight: "bold", title)
      #if subtitle != none {
        v(0.5em)
        text(size: 16pt, fill: luma(80), subtitle)
      }
      #v(2em)
      #if author != none { text(size: 14pt, author) }
      #v(1fr)
      #if edition != none { text(size: 11pt, edition); v(0.5em) }
      #if publisher != none { text(size: 11pt, publisher); v(0.5em) }
      #text(size: 11pt, date.display("[year]"))
    ]
  }

  // Copyright page
  pagebreak()
  {
    set par(first-line-indent: 0pt)
    v(1fr)
    set text(size: 9pt)
    if title != none { text(style: "italic", title); linebreak() }
    if author != none { [Copyright © #date.year() #author]; linebreak() }
    v(0.5em)
    [All rights reserved. No part of this publication may be reproduced, distributed, or transmitted in any form or by any means without the prior written permission of the author.]
    v(0.5em)
    if isbn != none { [ISBN: #isbn]; linebreak() }
    if edition != none { edition; linebreak() }
    v(0.5em)
    [Typeset with Typst]
  }

  // Dedication
  if dedication != none {
    pagebreak()
    v(1fr)
    align(center, text(style: "italic", dedication))
    v(2fr)
  }

  // Table of contents
  if toc {
    pagebreak()
    {
      set par(first-line-indent: 0pt)
      heading(outlined: false, numbering: none)[Contents]
      v(1em)
      outline(indent: 1.5em, depth: toc-depth)
    }
  }

  // Reset for main matter
  pagebreak()
  counter(page).update(1)
  set page(
    header: context {
      let page-num = counter(page).get().first()
      if page-num > 1 {
        let headings = query(selector(heading.where(level: 1)).before(here()))
        let sections = query(selector(heading.where(level: 2)).before(here()))
        let chapter-title = if headings.len() > 0 { headings.last().body } else { none }
        let section-title = if sections.len() > 0 { sections.last().body } else { none }

        if two-sided and not _is-odd(page-num) {
          if chapter-title != none {
            text(size: 9pt, style: "italic", fill: luma(100), chapter-title)
          }
        } else {
          let t = if section-title != none { section-title } else { chapter-title }
          if t != none {
            align(right, text(size: 9pt, style: "italic", fill: luma(100), t))
          }
        }
        v(0.3em)
        line(length: 100%, stroke: 0.3pt + luma(180))
      }
    },
    footer: context {
      let page-num = counter(page).get().first()
      if two-sided {
        if _is-odd(page-num) {
          align(right, text(size: 9pt, str(page-num)))
        } else {
          align(left, text(size: 9pt, str(page-num)))
        }
      } else {
        align(center, text(size: 9pt, str(page-num)))
      }
    },
  )

  // === MAIN CONTENT ===
  body

  // Bibliography
  if bibliography-file != none {
    pagebreak(weak: true)
    bibliography(bibliography-file, style: bibliography-style)
  }
}

#let front-matter(body) = {
  set page(numbering: "i")
  counter(page).update(1)
  body
}

#let main-matter(body) = {
  set page(numbering: "1")
  counter(page).update(1)
  body
}

#let back-matter(body) = {
  body
}

#let epigraph(quote, attribution: none) = {
  set par(first-line-indent: 0pt)
  block(inset: (left: 2em, right: 2em))[
    #text(style: "italic", quote)
    #if attribution != none {
      v(0.3em)
      align(right, text(size: 9pt, fill: luma(100), [--- #attribution]))
    }
  ]
  v(1em)
}

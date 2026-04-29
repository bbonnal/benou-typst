// Single-column academic paper layout

#import "../utils/colors.typ": accent-palette, set-accent
#import "../utils/typography.typ": font-serif, font-sans

#let paper(
  title: none,
  authors: (),
  affiliations: (),
  abstract: none,
  keywords: (),
  date: datetime.today(),
  accent: rgb("#2C5AA0"),
  logo: none,
  bibliography-file: none,
  bibliography-style: "apa",
  anonymous: false,
  draft: false,
  equation-numbering: "(1)",
  lang: "en",
  body,
) = {
  let pal = accent-palette(accent)

  set document(
    title: if title != none and type(title) == str { title } else { "" },
    author: if not anonymous { authors.map(a => if type(a) == dictionary { a.at("name", default: "") } else { str(a) }) } else { () },
  )

  set page(
    paper: "a4",
    margin: (left: 1in, right: 1in, top: 1in, bottom: 1in),
    header: context {
      let page-num = counter(page).get().first()
      if page-num > 1 {
        grid(
          columns: (1fr, auto),
          align: (left, right),
          text(size: 9pt, fill: luma(120), {
            if title != none {
              if type(title) == str and title.len() > 60 { title.slice(0, 57) + "..." }
              else { title }
            }
          }),
          text(size: 9pt, fill: luma(120), str(page-num)),
        )
        v(0.3em)
        line(length: 100%, stroke: 0.3pt + luma(200))
      }
    },
  )

  set text(font: font-serif, size: 11pt, lang: lang)
  set par(justify: true, leading: 0.65em, first-line-indent: (amount: 1.5em, all: true))
  set math.equation(numbering: equation-numbering)

  show heading: set text(font: font-sans)
  set heading(numbering: "1.1.1")

  show heading.where(level: 1): it => {
    v(1.5em)
    set text(size: 14pt, weight: "bold", fill: pal.dark)
    block(spacing: 0.8em, it)
    v(0.3em)
  }

  show heading.where(level: 2): it => {
    v(1em)
    set text(size: 12pt, weight: "bold", fill: pal.dark)
    block(spacing: 0.6em, it)
  }

  show heading.where(level: 3): it => {
    v(0.8em)
    set text(size: 11pt, weight: "bold", style: "italic")
    block(spacing: 0.5em, it)
  }

  // Draft watermark
  if draft {
    place(
      center + horizon,
      text(size: 72pt, fill: rgb(0, 0, 0, 8), weight: "bold",
        rotate(45deg, "DRAFT"))
    )
  }

  // Title block
  {
    set par(first-line-indent: 0pt)
    align(center)[
      #v(1em)
      #text(size: 18pt, weight: "bold", title)
      #v(1em)

      #if not anonymous {
        for (i, author) in authors.enumerate() {
          let name = if type(author) == dictionary { author.at("name", default: "") } else { str(author) }
          let aff = if type(author) == dictionary { author.at("affiliation", default: none) } else { none }
          let email = if type(author) == dictionary { author.at("email", default: none) } else { none }

          text(size: 11pt, name)
          if aff != none { super(str(aff)) }
          if i < authors.len() - 1 { [, ] }
        }
        v(0.5em)

        for (i, aff) in affiliations.enumerate() {
          text(size: 9pt, fill: luma(80))[#super(str(i + 1))#aff]
          linebreak()
        }
        v(0.3em)
      } else {
        text(size: 11pt, fill: luma(100))[Anonymous Submission]
        v(0.5em)
      }

      #text(size: 10pt, fill: luma(100), date.display("[month repr:long] [day], [year]"))
      #v(1.5em)
    ]
  }

  // Abstract
  if abstract != none {
    set par(first-line-indent: 0pt)
    block(inset: (left: 0.5in, right: 0.5in))[
      #text(weight: "bold", size: 10pt)[Abstract]
      #v(0.3em)
      #set text(size: 10pt)
      #abstract
    ]
    v(0.5em)
  }

  // Keywords
  if keywords.len() > 0 {
    set par(first-line-indent: 0pt)
    block(inset: (left: 0.5in, right: 0.5in))[
      #text(weight: "bold", style: "italic", size: 10pt)[Keywords: ]
      #text(size: 10pt, keywords.join(", "))
    ]
    v(1.5em)
  }

  // Body
  set-accent(accent)
  body

  // Bibliography
  if bibliography-file != none {
    pagebreak(weak: true)
    bibliography(bibliography-file, style: bibliography-style)
  }
}

// Double-column IEEE-style academic paper layout

#import "../utils/colors.typ": accent-palette, set-accent
#import "../utils/typography.typ": font-serif, font-sans

#let _roman-numeral(n) = {
  let numerals = ((1000, "M"), (900, "CM"), (500, "D"), (400, "CD"),
                  (100, "C"), (90, "XC"), (50, "L"), (40, "XL"),
                  (10, "X"), (9, "IX"), (5, "V"), (4, "IV"), (1, "I"))
  let result = ""
  let remaining = n
  for (value, symbol) in numerals {
    while remaining >= value {
      result += symbol
      remaining -= value
    }
  }
  result
}

#let ieee(
  title: none,
  authors: (),
  affiliations: (),
  abstract: none,
  keywords: (),
  date: datetime.today(),
  accent: rgb("#2C5AA0"),
  bibliography-file: none,
  journal: none,
  anonymous: false,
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
    paper: "us-letter",
    margin: (left: 0.625in, right: 0.625in, top: 0.75in, bottom: 1in),
    columns: 2,
    header: context {
      let page-num = counter(page).get().first()
      if page-num > 1 and journal != none {
        align(center, text(size: 8pt, fill: luma(120), upper(journal)))
        v(0.2em)
      }
    },
    footer: context {
      let page-num = counter(page).get().first()
      align(center, text(size: 9pt, str(page-num)))
    },
  )

  set text(font: font-serif, size: 10pt, lang: lang)
  set par(justify: true, leading: 0.52em)
  set math.equation(numbering: equation-numbering)

  // Heading numbering state
  let h1-counter = counter("ieee-h1")
  let h2-counter = counter("ieee-h2")

  show heading.where(level: 1): it => {
    h1-counter.step()
    h2-counter.update(0)
    v(1em)
    context {
      let num = h1-counter.get().first()
      align(center, text(size: 10pt, weight: "bold",
        upper[#_roman-numeral(num). #it.body]))
    }
    v(0.5em)
  }

  show heading.where(level: 2): it => {
    h2-counter.step()
    v(0.8em)
    context {
      let num = h2-counter.get().first()
      let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
      let letter = letters.at(calc.min(num - 1, 25))
      text(size: 10pt, style: "italic")[#letter. #it.body]
    }
    v(0.3em)
  }

  show heading.where(level: 3): it => {
    v(0.5em)
    text(size: 10pt, style: "italic")[#it.body]
    v(0.2em)
  }

  // Title block (spans both columns)
  place(top, scope: "parent", float: true, {
    set par(first-line-indent: 0pt)
    align(center)[
      #v(0.5em)
      #text(size: 24pt, weight: "bold", title)
      #v(0.8em)

      #if not anonymous {
        for (i, author) in authors.enumerate() {
          let name = if type(author) == dictionary { author.at("name", default: "") } else { str(author) }
          let aff = if type(author) == dictionary { author.at("affiliation", default: none) } else { none }
          let email = if type(author) == dictionary { author.at("email", default: none) } else { none }

          text(size: 11pt, name)
          if aff != none { super(str(aff)) }
          if i < authors.len() - 1 { [, ] }
        }
        linebreak()
        v(0.3em)

        for (i, aff) in affiliations.enumerate() {
          text(size: 9pt, style: "italic")[#super(str(i + 1))#aff]
          linebreak()
        }
      } else {
        text(size: 11pt, fill: luma(100))[Anonymous Submission]
      }

      #v(0.8em)
    ]

    // Abstract
    if abstract != none {
      block(width: 100%, inset: (left: 0.2in, right: 0.2in))[
        #set text(size: 9pt)
        #set par(justify: true)
        #text(weight: "bold", style: "italic")[Abstract---]#abstract
      ]
      v(0.3em)
    }

    // Keywords
    if keywords.len() > 0 {
      block(width: 100%, inset: (left: 0.2in, right: 0.2in))[
        #set text(size: 9pt)
        #text(weight: "bold", style: "italic")[Index Terms---]#text(style: "italic", keywords.join(", "))
      ]
      v(0.5em)
    }

    line(length: 100%, stroke: 0.5pt)
    v(0.5em)
  })

  set-accent(accent)
  body

  if bibliography-file != none {
    pagebreak(weak: true)
    bibliography(bibliography-file, style: "ieee")
  }
}

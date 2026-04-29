// Code block and inline code utilities

#import "../utils/colors.typ": accent-palette
#import "../utils/typography.typ": font-mono

#let code-block(
  code,
  lang: none,
  caption: none,
  line-numbers: false,
  accent: rgb("#2C5AA0"),
  background: luma(248),
  font-size: 9pt,
  inset: 10pt,
  radius: 3pt,
) = {
  let pal = accent-palette(accent)

  let raw-content = if type(code) == str {
    if lang != none { raw(code, lang: lang, block: true) }
    else { raw(code, block: true) }
  } else {
    code
  }

  let body = {
    set text(size: font-size, font: font-mono)
    if line-numbers {
      let lines = if type(code) == str {
        code.split("\n")
      } else {
        (repr(code),)
      }
      let num-width = calc.max(2, str(lines.len()).len()) * 0.6em + 0.5em
      grid(
        columns: (num-width, 1fr),
        column-gutter: 0.8em,
        ..lines.enumerate().map(((i, _line)) => (
          align(right, text(fill: luma(160), str(i + 1))),
          [],
        )).flatten(),
      )
      place(top + left, dx: num-width + 0.8em, raw-content)
    } else {
      raw-content
    }
  }

  let framed = block(
    width: 100%,
    fill: background,
    stroke: (left: 3pt + pal.base),
    radius: radius,
    inset: inset,
    body,
  )

  if caption != none {
    figure(framed, caption: caption, kind: raw, supplement: [Listing])
  } else {
    framed
  }
}

#let icode(body) = {
  box(
    fill: luma(240),
    inset: (x: 3pt, y: 1pt),
    radius: 2pt,
    text(size: 0.85em, font: font-mono, body),
  )
}

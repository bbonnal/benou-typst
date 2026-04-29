// Layout helpers: two-column blocks, margin notes, horizontal rules

#import "../utils/colors.typ": accent-palette

#let two-column(body, gutter: 1.5em) = {
  columns(2, gutter: gutter, body)
}

#let margin-note(
  body,
  side: right,
  dy: 0pt,
  width: 4cm,
  font-size: 8pt,
) = {
  let dx = if side == right { 100% + 0.5cm } else { -width - 0.5cm }
  place(
    side + top,
    dx: dx,
    dy: dy,
    block(
      width: width,
      text(size: font-size, fill: luma(100), body),
    ),
  )
}

#let hrule(
  label: none,
  stroke: 0.5pt,
  width: 100%,
  spacing: 1em,
  accent: none,
) = {
  let stroke-val = if accent != none { stroke + accent } else { stroke }

  v(spacing)
  if label != none {
    grid(
      columns: (1fr, auto, 1fr),
      column-gutter: 0.8em,
      align: horizon,
      line(length: 100%, stroke: stroke-val),
      if accent != none { text(fill: accent, label) } else { label },
      line(length: 100%, stroke: stroke-val),
    )
  } else {
    line(length: width, stroke: stroke-val)
  }
  v(spacing)
}

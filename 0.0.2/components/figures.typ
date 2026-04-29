// Figure utilities: captioned figures, side-by-side, grids, subfigures

#let fig(
  body,
  caption: none,
  width: auto,
  label: none,
  placement: none,
) = {
  let content = if width != auto {
    box(width: width, body)
  } else {
    body
  }

  if caption != none {
    figure(
      content,
      caption: caption,
      placement: placement,
    )
  } else {
    align(center, content)
  }
}

#let side-by-side(
  left,
  right,
  captions: (none, none),
  caption: none,
  gap: 1em,
  widths: (1fr, 1fr),
) = {
  let left-cap = captions.at(0, default: none)
  let right-cap = captions.at(1, default: none)

  let left-content = {
    align(center, left)
    if left-cap != none {
      align(center, text(size: 0.9em, emph(left-cap)))
    }
  }
  let right-content = {
    align(center, right)
    if right-cap != none {
      align(center, text(size: 0.9em, emph(right-cap)))
    }
  }

  let content = grid(
    columns: widths,
    column-gutter: gap,
    left-content,
    right-content,
  )

  if caption != none {
    figure(content, caption: caption)
  } else {
    content
  }
}

#let fig-grid(
  figures: (),
  captions: (),
  columns: 2,
  caption: none,
  gap: 1em,
) = {
  let cells = figures.enumerate().map(((i, f)) => {
    let cap = captions.at(i, default: none)
    {
      align(center, f)
      if cap != none {
        v(0.3em)
        align(center, text(size: 0.85em, emph[_(#cap)_]))
      }
    }
  })

  let content = grid(
    columns: (1fr,) * columns,
    column-gutter: gap,
    row-gutter: gap,
    ..cells,
  )

  if caption != none {
    figure(content, caption: caption)
  } else {
    content
  }
}

#let subfigure(
  body,
  caption: none,
  width: auto,
  numbering: "(a)",
) = {
  let content = if width != auto {
    box(width: width, align(center, body))
  } else {
    align(center, body)
  }

  figure(
    content,
    caption: caption,
    numbering: numbering,
    kind: "subfigure",
    supplement: [],
  )
}

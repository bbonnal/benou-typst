// Figure utilities: captioned figures, side-by-side, grids, subfigures
//
//   fig(body, caption:, placement:)   single captioned figure
//   subfig(body, caption:)            a cell of fig-grid; auto "(a)", "(b)", …
//   fig-grid(..cells, columns:, caption:, gutter:)
//                                     ONE numbered figure containing a grid
//
// A grid cell written as a content block can carry a label —
// `[#subfig(image(..), caption: [..]) <fig:x-a>]` — and @fig:x-a renders
// "Figure 3(a)" (wired up by the show rules in the report layout).

#let fig(
  body,
  caption: none,
  width: auto,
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
  captions: (),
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

// One cell of a fig-grid. A real figure of kind "subfigure" whose counter is
// reset per parent grid, so panels are labelled "(a)", "(b)", … consistently
// and can be referenced individually via a label on the cell.
#let subfig(body, caption: none) = figure(
  body,
  caption: caption,
  kind: "subfigure",
  supplement: none,
  numbering: "(a)",
)

// Renders a subfigure cell (dispatched from the report layout's show rule).
// Body, then "(a) caption" in small italic.
#let subfig-cell(it) = {
  set align(center)
  block(above: 0.4em, below: 0.4em, {
    set image(width: 100%) // unsized subfigure images fill the cell
    it.body
    if it.caption != none {
      v(0.3em)
      text(size: 0.85em, weight: "semibold")[#it.counter.display(it.numbering) ]
      text(size: 0.85em, style: "italic")[#it.caption.body]
    }
  })
}

// One numbered figure whose body is a grid of `subfig` cells (or any content):
// related panels share a single number, a joint caption and an optional label.
//   #fig-grid(
//     subfig(image("a.png"), caption: [Left.]),
//     subfig(image("b.png"), caption: [Right.]),
//     caption: [What the pair shows together.],
//   ) <fig:pair>
// The legacy named form (figures: (..), captions: (..)) keeps its old rendering.
#let fig-grid(
  ..cells,
  figures: (),
  captions: (),
  columns: 2,
  caption: none,
  gap: 1em,
  gutter: auto,
  placement: none,
) = {
  let gutter = if gutter == auto { gap } else { gutter }

  if figures.len() > 0 {
    // Legacy path: plain cells with hand-written "(a) …" captions; only a
    // caption: makes it a numbered figure.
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
      column-gutter: gutter,
      row-gutter: gutter,
      ..cells,
    )

    if caption != none {
      figure(content, caption: caption)
    } else {
      content
    }
  } else {
    figure(
      {
        // restart sub-labels at (a) for this grid
        counter(figure.where(kind: "subfigure")).update(0)
        // unsized images fill their cell; an explicit image(.., width:) wins
        set image(width: 100%)
        grid(
          columns: (1fr,) * columns,
          column-gutter: gutter,
          row-gutter: gutter,
          ..cells.pos(),
        )
      },
      caption: caption,
      placement: placement,
      kind: image, // inherits the "Figure" supplement + image numbering
    )
  }
}

// Figure utilities: captioned figures, side-by-side, grids, subfigures
//
//   fig(body, caption:, placement:)   single captioned figure
//   subfig(body, caption:)            a cell of fig-grid; auto "(a)", "(b)", …
//   fig-grid(..cells, columns:, caption:, gutter:)
//                                     ONE numbered figure containing a grid
//   schematic(image(..), factor:)     image at a fixed multiple of its natural
//                                     size, so 1px strokes keep one weight
//
// A grid cell written as a content block can carry a label —
// `[#subfig(image(..), caption: [..]) <fig:x-a>]` — and @fig:x-a renders
// "Figure 3(a)" (wired up by `figure-rules`, which every layout applies).

// An image rendered at a fixed multiple of its natural size — for line drawings
// where the *stroke weight* has to stay constant across figures, not the width.
// SVG px are read at 96 dpi (1px = 0.75pt), so the default factor 1 puts a 1px
// stroke at 0.75pt in every schematic, whatever canvas it was drawn on.
//
// Do not reach for `scale()` to do this; it cannot. `image(width: auto)` means
// "natural size, shrunk to fit the container", and `scale(f)` lays its child out
// in region ÷ f — so any image wider than region ÷ f is shrunk by f and then
// scaled back up, landing at container width for *every* f. The effective factor
// silently becomes container ÷ natural-width, which differs per file: measured in
// one 217pt fig-grid cell at scale(300%), a 100px-wide canvas rendered its 1px
// stroke at 2.160pt while a 400px-wide one rendered 0.600pt. An explicit width
// defeats shrink-to-fit, which is what this does.
//
// Caveat: a factor-N figure is 0.75pt × N × canvas-px wide, so at the default
// factor 1 it fits the report text block (451pt = A4 − 1in margins) up to a
// 601px canvas, and roughly 289px per cell in a 2-up fig-grid. Overflow is
// silent — Typst does not warn. Either draw to one canvas convention or pass
// `factor:`; raising the factor lowers those limits proportionally.
//
// Takes the image itself, not a path — like fig() and subfig() do. A path would
// resolve relative to *this* file rather than the calling document, so
// `schematic(image("assets/figures/x.svg"))` is the correct form.
#let schematic(body, factor: 1) = {
  // Guard the easy mistake. Handed a path string, the old code silently
  // *typeset the path as text* inside the figure and compiled clean, which is
  // far worse than failing. Checked outside the context block so it errors at
  // once rather than lazily at layout.
  if type(body) == str {
    panic(
      "schematic() takes the image, not a path — write "
        + "schematic(image(\"" + body + "\")). "
        + "A path resolved inside the package would look for the file next to "
        + "figures.typ, not next to your document.",
    )
  }
  if type(body) != content {
    panic("schematic() expects content, got " + str(type(body)) + ".")
  }

  context {
    // Measure with any ambient `set image` neutralised: fig-grid puts
    // `width: 100%` on its cells, and measure() runs in an unbounded region,
    // where 100% resolves to 0pt and would collapse the figure to nothing.
    let natural = measure({
      set image(width: auto, height: auto)
      body
    })
    // The nearer set rule wins over any ambient one, so this survives fig-grid.
    set image(width: factor * natural.width)
    body
  }
}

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

// Renders a subfigure cell (dispatched from `figure-rules` below).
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

// The show rules that make figures behave, applied by every layout with
// `show: figure-rules`. They have to live in a layout rather than in the
// helpers themselves: a `show figure: ...` written inside fig-grid or
// styled-table would return styled content wrapping the figure, and a trailing
// <fig:…>/<tab:…> label would attach to the wrapper instead ("cannot reference
// styled"). Bundling them here is what keeps the five layouts agreeing —
// subfigures used to render un-lettered outside the report, and slides had no
// breakable-table rule at all.
#let figure-rules(body) = {
  // A figure is an unbreakable block by default, so a captioned table taller
  // than the text area overflows the page and prints its caption over the last
  // rows. Individual tables opt out with breakable: false, which pins the body
  // instead of the figure.
  show figure.where(kind: table): set block(breakable: true)

  // fig-grid cells: "(a) caption" under the panel instead of a full figure line
  show figure.where(kind: "subfigure"): it => subfig-cell(it)

  // Subfigure references: a labelled grid cell — [#subfig(..) <fig:x-a>] —
  // referenced with @fig:x-a renders "Figure N(a)" (parent number + letter).
  show ref: it => {
    let el = it.element
    if el != none and el.func() == figure and el.kind == "subfigure" {
      let parent = numbering("1", ..counter(figure.where(kind: image)).at(el.location()))
      let sub = numbering(el.numbering, ..counter(figure.where(kind: "subfigure")).at(el.location()))
      link(el.location())[Figure #parent#sub]
    } else {
      it
    }
  }

  body
}

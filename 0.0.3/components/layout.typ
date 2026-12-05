// Layout helpers: two-column blocks, margin notes, horizontal rules,
// landscape pages, and the appendix switch.
#import "../utils/i18n.typ": t
#import "../utils/theme.typ": ink, rule


#let two-column(body, gutter: 1.5em) = {
  columns(2, gutter: gutter, body)
}

// Sized to fit the report layout's 1in page margin: gap into the margin,
// then the note, ending just inside the page edge.
#let margin-note(
  body,
  side: right,
  dy: 0pt,
  width: 2cm,
  gap: 4mm,
  font-size: 7pt,
) = {
  let dx = if side == right { width + gap } else { -(width + gap) }
  place(
    side + top,
    dx: dx,
    dy: dy,
    block(
      width: width,
      text(size: font-size, fill: ink.soft, body),
    ),
  )
}

#let hrule(
  label: none,
  stroke: rule.base,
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


// Content on its own landscape page — the only way to fit a table or a diagram
// that is wider than the text block without shrinking it to illegibility.
//
// `page()` already opens a new page and hands the old settings back afterwards,
// so paper, margins, header and footer all carry over and only the orientation
// changes. Put the section heading *before* the call: a level-1 heading inside
// would fire the report's own page break and leave an empty landscape page in
// front of the content. The usual shape is a portrait section that refers to a
// landscape figure or table by label.
//
//   = Measurements
//   The full matrix is in @tab:wide.
//   #landscape[
//     #styled-table(..., caption: [Every channel.]) <tab:wide>
//   ]
//
// `margin:` gives one page a wider bleed for a drawing that needs the whole
// sheet. It also drops the running header and footer, because they live *in*
// the margin: shrink it to 1cm and they are drawn off the edge of the page,
// clipped mid-glyph. Asking for a bleed page is asking for the chrome to get
// out of the way, so that is the default — `chrome: true` keeps them, and is
// only safe if the margin you pass still leaves room (roughly 2cm).
#let landscape(body, margin: none, chrome: auto) = {
  let keep-chrome = if chrome == auto { margin == none } else { chrome }
  let args = (:)
  if margin != none { args.insert("margin", margin) }
  if not keep-chrome { args.insert("header", none); args.insert("footer", none) }
  page(flipped: true, ..args, body)
}

// Everything after this is an appendix: `#show: appendix` once, after the body.
//
//   = Conclusions       →  a numbered or unnumbered body section
//   #show: appendix
//   = Test bench        →  "Appendix A  Test bench"
//   = Raw data          →  "Appendix B  Raw data"
//
// Sections letter from A, and figures, tables, listings and equations restart
// inside each appendix and carry its letter — Figure A.1, A.2, then B.1 — which
// is the convention that lets an appendix be added or moved without renumbering
// the body. References follow automatically, because the numbering is the real
// figure counter rather than a hand-written label.
//
// The word is localised from the document's `lang:`; pass `label:` to override
// it, or `label: none` for bare "A", "B" headings.
#let appendix(body, label: auto) = context {
  let lbl = if label == auto { t(text.lang, "appendix") } else { label }

  counter(heading).update(0)
  set heading(numbering: (..n) => {
    if n.pos().len() == 1 {
      let letter = numbering("A", n.pos().first())
      if lbl == none { letter } else { [#lbl #letter] }
    } else {
      numbering("A.1", ..n.pos())
    }
  })

  // Each appendix restarts its own figure, table, listing and equation numbers.
  show heading.where(level: 1): it => {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: raw)).update(0)
    counter(math.equation).update(0)
    it
  }

  // "A.1" = current appendix letter + the element's own count.
  let lettered(fmt) = n => numbering(fmt, counter(heading).get().first(), n)
  show figure.where(kind: image): set figure(numbering: lettered("A.1"))
  show figure.where(kind: table): set figure(numbering: lettered("A.1"))
  show figure.where(kind: raw): set figure(numbering: lettered("A.1"))
  set math.equation(numbering: lettered("(A.1)"))

  body
}

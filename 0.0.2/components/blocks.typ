// Block helpers: blockquote, checklist, progress bar, timeline

#import "../utils/colors.typ": accent-palette, get-accent

#let blockquote(
  body,
  attribution: none,
  accent: auto,
  width: 100%,
  inset: 12pt,
  radius: 3pt,
) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)
  block(
    width: width,
    stroke: (left: 3pt + pal.base),
    fill: pal.tint,
    radius: radius,
    inset: inset,
    {
      text(style: "italic", body)
      if attribution != none {
        v(0.4em)
        align(right, text(size: 0.9em, fill: pal.dark, [#sym.dash.em #attribution]))
      }
    },
  )
}

#let check(body, done: true) = (body: body, done: done)

#let checklist(accent: auto, gap: 0.4em, ..items) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)
  for item in items.pos() {
    let entry = if type(item) == dictionary { item } else { (body: item, done: false) }
    let marker = if entry.done {
      text(fill: pal.base, weight: "bold")[#sym.checkmark]
    } else {
      text(fill: luma(180))[#sym.ballot]
    }
    block(spacing: gap, {
      marker
      h(0.4em)
      entry.body
    })
  }
}

#let progress-bar(
  value,
  max: 100,
  label: none,
  accent: auto,
  height: 0.7em,
  radius: 3pt,
  width: 100%,
) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)
  let pct = calc.clamp(value / max * 100, 0, 100)

  let bar = block(
    width: width,
    height: height,
    radius: radius,
    fill: pal.tint,
    clip: true,
    place(
      left + top,
      block(width: pct * 1%, height: 100%, fill: pal.base, radius: radius),
    ),
  )

  if label != none {
    grid(
      columns: (1fr, auto),
      column-gutter: 0.6em,
      align: (left + horizon, right + horizon),
      bar,
      text(size: 0.85em, fill: pal.dark, label),
    )
  } else {
    bar
  }
}

#let timeline-entry(date, title, description: none) = (
  date: date,
  title: title,
  description: description,
)

#let timeline(
  entries,
  accent: auto,
  dot-size: 6pt,
  line-width: 2pt,
  gap: 0.8em,
) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)
  let col-width = dot-size + 8pt

  let cells = ()
  for (i, entry) in entries.enumerate() {
    let is-last = i == entries.len() - 1
    cells.push({
      if not is-last {
        place(center + top, dy: dot-size / 2, rect(width: line-width, height: 1000pt, fill: pal.base))
      }
      circle(radius: dot-size / 2, fill: pal.base, stroke: none)
    })
    cells.push({
      text(size: 0.85em, fill: pal.dark, weight: "bold", entry.date)
      h(0.5em)
      text(weight: "bold", entry.title)
      if entry.description != none {
        v(0.2em)
        entry.description
      }
    })
  }

  block(clip: true, width: 100%, grid(
    columns: (col-width, 1fr),
    column-gutter: 0.8em,
    row-gutter: gap,
    align: (center + top, left + top),
    ..cells,
  ))
}

// Table utilities: styled, key-value, status, wide, and compact tables

#import "../utils/colors.typ": accent-palette, status-color, get-accent

// Status cell. Both call forms work: scell([0.75], "bad") and
// scell([0.75], status: "bad"). Vocabulary: good/pass, warn, bad/fail.
#let scell(body, ..args, status: none) = {
  let status = if args.pos().len() > 0 { args.pos().first() } else { status }
  let bg = status-color(status)
  if bg != none {
    table.cell(fill: bg, body)
  } else {
    body
  }
}

#let styled-table(
  columns: (),
  header: (),
  accent: auto,
  even-fill: auto,
  odd-fill: white,
  stroke: 0.5pt,
  inset: 8pt,
  caption: none,
  ..rows,
) = {
  // The figure must stay outside the context block, so a trailing <tab:…>
  // label lands on the figure and @tab:… references resolve.
  let content = context {
    let accent = if accent == auto { get-accent() } else { accent }
    let columns = if columns == () and header.len() > 0 { (1fr,) + (auto,) * (header.len() - 1) } else { columns }
    let pal = accent-palette(accent)
    let ef = if even-fill == auto { pal.tint } else { even-fill }

    table(
      columns: columns,
      stroke: stroke,
      inset: inset,
      fill: (_, row) => {
        if row == 0 { pal.light }
        else if calc.rem(row, 2) == 0 { ef }
        else { odd-fill }
      },
      align: (col, _) => if col == 0 { left } else { center },
      ..header.map(c => table.cell(align(center, text(weight: "bold", c)))),
      ..rows.pos().flatten(),
    )
  }

  if caption != none {
    figure(content, caption: caption, kind: table, supplement: [Table])
  } else {
    content
  }
}

// Key/value table. The data — a dictionary (insertion order preserved) or an
// array of (key, value) pairs — can be passed positionally or as data:.
#let kv-table(
  ..args,
  data: (),
  key-width: 30%,
  accent: auto,
  stroke: 0.5pt,
  inset: 8pt,
  caption: none,
) = {
  let data = if args.pos().len() > 0 { args.pos().first() } else { data }

  let content = context {
    let accent = if accent == auto { get-accent() } else { accent }
    let pal = accent-palette(accent)
    let pairs = if type(data) == dictionary {
      data.pairs().map(((k, v)) => (k, v))
    } else {
      data
    }

    let cells = pairs.map(((k, v)) => (
      table.cell(fill: pal.tint, text(weight: "bold", k)),
      v,
    )).flatten()

    table(
      columns: (key-width, 1fr),
      stroke: stroke,
      inset: inset,
      ..cells,
    )
  }

  if caption != none {
    figure(content, caption: caption, kind: table, supplement: [Table])
  } else {
    content
  }
}

#let status-table(
  columns: (),
  header: (),
  accent: auto,
  stroke: 0.5pt,
  inset: 8pt,
  caption: none,
  ..rows,
) = {
  let content = context {
    let accent = if accent == auto { get-accent() } else { accent }
    let columns = if columns == () and header.len() > 0 { (1fr,) + (auto,) * (header.len() - 1) } else { columns }
    let pal = accent-palette(accent)

    table(
      columns: columns,
      stroke: stroke,
      inset: inset,
      fill: (_, row) => if row == 0 { pal.light } else { none },
      ..header.map(c => table.cell(align(center, text(weight: "bold", c)))),
      ..rows.pos().flatten(),
    )
  }

  if caption != none {
    figure(content, caption: caption, kind: table, supplement: [Table])
  } else {
    content
  }
}

#let wide-table(
  first-column-header: [],
  headers: (),
  rows: (),
  row-names: (),
  color-status: none,
  cols-per-table: 10,
  accent: auto,
  stroke: 0.5pt,
  inset: 6pt,
  font-size: 8pt,
  caption: none,
) = {
  let content = context {
    let accent = if accent == auto { get-accent() } else { accent }
    let pal = accent-palette(accent)
    let num-cols = headers.len()
    let num-chunks = calc.ceil(num-cols / cols-per-table)

    let chunks = range(num-chunks).map(chunk-idx => {
      let start = chunk-idx * cols-per-table
      let end = calc.min(start + cols-per-table, num-cols)
      let chunk-headers = headers.slice(start, end)
      let chunk-cols = (auto,) + chunk-headers.map(_ => 1fr)

      let chunk-cells = ()
      chunk-cells.push(table.cell(fill: pal.light, align(center, text(weight: "bold", first-column-header))))
      for h in chunk-headers {
        chunk-cells.push(table.cell(fill: pal.light, align(center, text(weight: "bold", h))))
      }

      for (row-idx, row) in rows.enumerate() {
        let name = if row-idx < row-names.len() { row-names.at(row-idx) } else { [] }
        chunk-cells.push(text(weight: "bold", name))
        for col-idx in range(start, end) {
          let val = if col-idx < row.len() { row.at(col-idx) } else { [] }
          if color-status != none {
            let st = color-status.at(row-idx, default: ()).at(col-idx, default: none)
            chunk-cells.push(scell(val, status: st))
          } else {
            chunk-cells.push(val)
          }
        }
      }

      block(breakable: false, {
        set text(size: font-size)
        table(
          columns: chunk-cols,
          stroke: stroke,
          inset: inset,
          align: center,
          ..chunk-cells,
        )
      })
    })

    chunks.join(v(1em))
  }

  if caption != none {
    figure(content, caption: caption, kind: table, supplement: [Table])
  } else {
    content
  }
}

// Wide table, positional form: a wide data table (e.g. one column per
// measured part) chunked into blocks, the row-name column repeated per chunk.
//   first-col-header: title of the repeated name column
//   headers:   column titles, one per data column
//   rows:      array of rows, each an array of cells (same width as headers)
//   row-names: one name per row, shown on the left of every chunk
//   status:    optional matrix (same shape as rows) of "good"/"warn"/"bad"/none
// Same rendering as wide-table; wrap in fig(.., caption:) for a numbered table.
#let split-table(
  first-col-header,
  headers,
  rows,
  row-names,
  status: none,
  cols-per-table: 10,
  accent: auto,
  caption: none,
) = wide-table(
  first-column-header: first-col-header,
  headers: headers,
  rows: rows,
  row-names: row-names,
  color-status: status,
  cols-per-table: cols-per-table,
  accent: accent,
  caption: caption,
)

#let compact-table(
  columns: (),
  header: (),
  accent: auto,
  font-size: 8pt,
  inset: 4pt,
  stroke: 0.5pt,
  caption: none,
  ..rows,
) = {
  let content = context {
    let accent = if accent == auto { get-accent() } else { accent }
    let columns = if columns == () and header.len() > 0 { (1fr,) + (auto,) * (header.len() - 1) } else { columns }
    let pal = accent-palette(accent)

    set text(size: font-size)
    table(
      columns: columns,
      stroke: stroke,
      inset: inset,
      fill: (_, row) => {
        if row == 0 { pal.light }
        else if calc.rem(row, 2) == 0 { pal.tint }
        else { white }
      },
      align: center,
      ..header.map(c => table.cell(align(center, text(weight: "bold", c)))),
      ..rows.pos().flatten(),
    )
  }

  if caption != none {
    figure(content, caption: caption, kind: table, supplement: [Table])
  } else {
    content
  }
}

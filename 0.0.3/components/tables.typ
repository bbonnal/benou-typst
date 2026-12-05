// Table utilities: styled, key-value, status, wide, and compact tables

#import "../utils/colors.typ": accent-palette, status-color, get-accent
#import "../utils/i18n.typ": t
#import "../utils/theme.typ": rule

// Default column widths for a header of n columns, unless the caller supplied
// its own. An explicit () means "no header, no default".
//
// The leading label column takes its natural width and the rest share what is
// left. The reverse — a leading 1fr — starves that column whenever a later
// auto column holds prose, because auto claims its content's natural width
// first and fr only ever divides the remainder: past a paragraph or so the
// first column collapses to a few characters and overprints its neighbour.
// `header: ([A])` is content, not a one-element array — the parentheses look
// like a tuple but only a trailing comma makes one. Accepting both spellings
// turns a baffling "element text has no method `len`" into the table the
// author meant.
#let _as-cells(x) = if type(x) == array { x } else if x == none { () } else { (x,) }

#let _columns-for(columns, n) = {
  if columns != () or n == 0 { columns } else { (auto,) + (1fr,) * (n - 1) }
}

// Shared figure tail. No `supplement:` is passed: typst localises the word
// itself from `set text(lang:)` ("Table" / "Tableau" / "Tabelle"), and pinning
// it to English was what made a French report say "Table 1" over French prose.
// English output is unchanged.
//
// The caller passes the already-built content — including
// its context block — so a trailing <tab:…> label lands on the figure and
// @tab:… references resolve. That rules out a `show figure: set block(…)`
// here: a show rule returns styled content wrapping the figure, and the label
// would attach to the wrapper instead ("cannot reference styled"). Letting a
// captioned table break across pages is therefore the layout's job — see the
// `show figure.where(kind: table)` rule in layouts/. What this can do locally
// is the opposite, pinning a table whole, since that only styles the body.
#let _table-figure(content, caption, breakable: true) = {
  let body = if breakable { content } else { block(breakable: false, content) }
  if caption != none {
    figure(body, caption: caption, kind: table)
  } else {
    body
  }
}

// Bold header row, wrapped in table.header so it repeats when the table
// breaks across pages. Cells are centred on their own while align is auto;
// once the caller pins an alignment it governs the header too, so a table set
// to align: left is left-aligned throughout. `align` shadows the built-in
// inside this scope, hence std.align. Returns an array so call sites can
// spread it — empty when there is no header.
#let _header-cells(header, align) = {
  if header.len() == 0 { return () }
  let cells = header.map(c => {
    let cell = text(weight: "bold", c)
    table.cell(if align == auto { std.align(center, cell) } else { cell })
  })
  (table.header(..cells),)
}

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
  align: auto,
  accent: auto,
  even-fill: auto,
  odd-fill: white,
  stroke: rule.base,
  inset: 8pt,
  caption: none,
  breakable: true,
  ..rows,
) = {
  let content = context {
    let accent = if accent == auto { get-accent() } else { accent }
    let header = _as-cells(header)
    let columns = _columns-for(columns, header.len())
    let pal = accent-palette(accent)
    let ef = if even-fill == auto { pal.tint } else { even-fill }

    table(
      columns: columns,
      stroke: stroke,
      inset: inset,
      fill: (_, row) => {
        if row == 0 { pal.header }
        else if calc.rem(row, 2) == 0 { ef }
        else { odd-fill }
      },
      align: if align == auto { (col, _) => if col == 0 { left } else { center } } else { align },
      .._header-cells(header, align),
      ..rows.pos().flatten(),
    )
  }

  _table-figure(content, caption, breakable: breakable)
}

// Key/value table. The data — a dictionary (insertion order preserved) or an
// array of (key, value) pairs — can be passed positionally or as data:.
#let kv-table(
  ..args,
  data: (),
  key-width: 30%,
  accent: auto,
  stroke: rule.base,
  inset: 8pt,
  caption: none,
  breakable: true,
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

  _table-figure(content, caption, breakable: breakable)
}

#let status-table(
  columns: (),
  header: (),
  align: auto,
  accent: auto,
  stroke: rule.base,
  inset: 8pt,
  caption: none,
  breakable: true,
  ..rows,
) = {
  let content = context {
    let accent = if accent == auto { get-accent() } else { accent }
    let header = _as-cells(header)
    let columns = _columns-for(columns, header.len())
    let pal = accent-palette(accent)

    table(
      columns: columns,
      stroke: stroke,
      inset: inset,
      fill: (_, row) => if row == 0 { pal.header } else { none },
      align: align,
      .._header-cells(header, align),
      ..rows.pos().flatten(),
    )
  }

  _table-figure(content, caption, breakable: breakable)
}

#let wide-table(
  first-column-header: [],
  headers: (),
  rows: (),
  row-names: (),
  color-status: none,
  cols-per-table: 10,
  accent: auto,
  stroke: rule.base,
  inset: 6pt,
  font-size: 8pt,
  caption: none,
  breakable: true,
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
      chunk-cells.push(table.cell(fill: pal.header, align(center, text(weight: "bold", first-column-header))))
      for h in chunk-headers {
        chunk-cells.push(table.cell(fill: pal.header, align(center, text(weight: "bold", h))))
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

  _table-figure(content, caption, breakable: breakable)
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
  breakable: true,
) = wide-table(
  first-column-header: first-col-header,
  headers: headers,
  rows: rows,
  row-names: row-names,
  color-status: status,
  cols-per-table: cols-per-table,
  accent: accent,
  caption: caption,
  breakable: breakable,
)

#let compact-table(
  columns: (),
  header: (),
  align: auto,
  accent: auto,
  font-size: 8pt,
  inset: 4pt,
  stroke: rule.base,
  caption: none,
  breakable: true,
  ..rows,
) = {
  let content = context {
    let accent = if accent == auto { get-accent() } else { accent }
    let header = _as-cells(header)
    let columns = _columns-for(columns, header.len())
    let pal = accent-palette(accent)

    set text(size: font-size)
    table(
      columns: columns,
      stroke: stroke,
      inset: inset,
      fill: (_, row) => {
        if row == 0 { pal.header }
        else if calc.rem(row, 2) == 0 { pal.tint }
        else { white }
      },
      align: if align == auto { center } else { align },
      .._header-cells(header, align),
      ..rows.pos().flatten(),
    )
  }

  _table-figure(content, caption, breakable: breakable)
}

// Sign-off block: who prepared, reviewed and approved the document, with a
// ruled box to sign in. Technical reports, engineering policies and proposals
// — three of the types `benou new` offers — are rarely issued without one.
//
//   #signatures(
//     (role: "Prepared by", name: "B. Bonnal"),
//     (role: "Reviewed by", name: "M. Dupont"),
//     (role: "Approved by", name: "A. Meier", date: "2026-09-11"),
//   )
//
// Each entry is a dictionary; `role` and `name` are shown as given, `date` is
// optional and left blank to be filled in by hand. Column headings follow the
// document's `lang:`. Pass `caption:` to make it a numbered table.
#let signatures(
  ..people,
  height: 1.4cm,
  accent: auto,
  stroke: rule.base,
  inset: 8pt,
  caption: none,
  breakable: false,
) = {
  let entries = people.pos()

  let content = context {
    let accent = if accent == auto { get-accent() } else { accent }
    let pal = accent-palette(accent)
    let head = (role: t(text.lang, "role"), name: t(text.lang, "name"),
                date: t(text.lang, "date"), signature: t(text.lang, "signature"))

    table(
      columns: (auto, 1fr, auto, 40%),
      stroke: stroke,
      inset: inset,
      align: (left, left, left, left),
      table.header(
        ..(head.role, head.name, head.date, head.signature).map(h =>
          table.cell(fill: pal.header, text(weight: "bold", h))),
      ),
      ..entries
        .map(p => (
          text(weight: "bold", p.at("role", default: "")),
          p.at("name", default: ""),
          p.at("date", default: ""),
          // Empty, but tall enough to sign in.
          block(height: height, width: 100%, []),
        ))
        .flatten()
    )
  }

  _table-figure(content, caption, breakable: breakable)
}

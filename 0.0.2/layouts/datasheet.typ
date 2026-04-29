// Datasheet layout — technical product datasheet

#import "../utils/colors.typ": accent-palette, set-accent, get-accent
#import "../utils/typography.typ": font-sans
#import "../utils/watermark.typ": draft-watermark
#import "../utils/versioning.typ": git-stamp, has-git
#import "../utils/docid.typ": format-doc-id
#import "../components/tables.typ": kv-table as _kv-table

#let default-logo = read("../assets/logo.pdf", encoding: none)

#let datasheet(
  title: none,
  subtitle: none,
  part-number: none,
  part-revision: none,
  date: datetime.today(),
  status: "Preliminary",
  key-specs: (),
  features: (),
  applications: (),
  logo: default-logo,
  company: "Benou",
  draft: false,
  accent: black,
  lang: "en",
  show-git: auto,
  doc-id: none,
  code: "BENOU",
  sequence: none,
  year: none,
  revision: none,
  body,
) = {
  let show-git-stamp = if show-git == auto { has-git } else { show-git }
  let the-doc-id = format-doc-id(doc-id: doc-id, code: code, sequence: sequence, year: year, date: date, doc-type: "Datasheet", revision: revision)
  let pal = accent-palette(accent)

  let watermark-bg = if draft { draft-watermark("DRAFT") }

  set page(
    paper: "a4",
    margin: (left: 0.6in, right: 0.6in, top: 0.9in, bottom: 0.6in),
    background: watermark-bg,
    header: context {
      let page-num = counter(page).get().first()
      if page-num == 1 {
        grid(
          columns: (auto, 1fr, auto),
          align: (left + horizon, center, right + horizon),
          { if logo != none { image(logo, height: 2em) } },
          [],
          {
            if part-number != none { text(size: 9pt, weight: "bold", part-number) }
            if part-revision != none { text(size: 8pt)[ Rev. #part-revision] }
            if status != none { text(size: 8pt, fill: luma(100))[ — #status] }
          },
        )
      } else {
        grid(
          columns: (1fr, auto),
          align: (left, right),
          {
            let headings = query(selector(heading).before(here()))
            if headings.len() > 0 { text(size: 9pt, headings.last().body) }
          },
          {
            if part-number != none {
              text(size: 9pt, part-number)
              if part-revision != none { text(size: 8pt)[ Rev. #part-revision] }
            }
          },
        )
      }
      v(0.15em)
      line(length: 100%, stroke: 0.8pt + pal.base)
    },
    footer: context {
      let page-num = counter(page).get().first()
      let total = counter(page).final().first()
      line(length: 100%, stroke: 0.3pt + pal.border)
      v(0.2em)
      grid(
        columns: (1fr, auto, 1fr),
        align: (left, center, right),
        text(size: 7pt, fill: luma(120))[#if the-doc-id != none [#the-doc-id | ]#if status != none [#status | ]#date.display("[year]-[month]-[day]")],
        text(size: 7pt, fill: luma(120), {
          company
          if show-git-stamp { linebreak(); git-stamp(size: 7pt, color: luma(120)) }
        }),
        text(size: 7pt, fill: luma(120))[#page-num / #total],
      )
    },
  )

  set text(font: font-sans, size: 9pt, lang: lang)
  set par(justify: true)

  show heading.where(level: 1): it => {
    v(0.8em)
    block(width: 100%, below: 0.4em, {
      text(size: 10pt, weight: "bold", upper(it.body))
      v(0.15em)
      line(length: 100%, stroke: 0.8pt + pal.dark)
    })
  }

  show heading.where(level: 2): it => {
    v(0.6em)
    text(size: 9pt, weight: "bold", it.body)
    v(0.1em)
    line(length: 100%, stroke: 0.3pt + pal.subtle)
    v(0.3em)
  }

  show heading.where(level: 3): it => {
    v(0.4em)
    text(size: 9pt, weight: "bold", it.body)
    v(0.2em)
  }

  // Front matter
  {
    set par(first-line-indent: 0pt)

    if title != none {
      text(size: 16pt, weight: "bold", title)
      linebreak()
    }

    if subtitle != none {
      text(size: 11pt, fill: luma(80), subtitle)
      v(0.6em)
    } else if title != none {
      v(0.6em)
    }

    if key-specs.len() > 0 or features.len() > 0 {
      grid(
        columns: if key-specs.len() > 0 and features.len() > 0 { (1fr, 1fr) } else { (1fr,) },
        column-gutter: 1em,
        {
          if key-specs.len() > 0 {
            text(weight: "bold", size: 9pt)[Key Specifications]
            v(0.3em)
            {
              set text(size: 8pt)
              _kv-table(data: key-specs.map(spec => (spec.label, spec.value)), key-width: auto, accent: accent, inset: 4pt, stroke: 0.5pt + luma(180))
            }
          }
        },
        {
          if features.len() > 0 {
            text(weight: "bold", size: 9pt)[Features]
            v(0.3em)
            set text(size: 8pt)
            for feat in features {
              [- #feat]
            }

            if applications.len() > 0 {
              v(0.5em)
              text(weight: "bold", size: 9pt)[Applications]
              v(0.3em)
              for app in applications {
                [- #app]
              }
            }
          }
        },
      )
      v(0.8em)
      line(length: 100%, stroke: 0.5pt + pal.subtle)
      v(0.5em)
    }
  }

  set-accent(accent)
  body
}

// Internal datasheet table helper
#let _ds-table(rows, cols, header, alternating: true, caption: none, accent: auto) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)

  let content = {
    set text(size: 8pt)
    table(
      columns: cols,
      stroke: 0.5pt + luma(180),
      inset: 4pt,
      fill: (_, row) => if row == 0 { pal.light } else if alternating and calc.rem(row, 2) == 0 { pal.tint } else { white },
      align: (left,) + (center,) * (cols.len() - 1),
      ..header.map(h => table.cell(text(weight: "bold", h))),
      ..rows.map(row => row.map(cell => cell)).flatten(),
    )
  }

  if caption != none {
    figure(content, caption: caption, kind: table, supplement: [Table])
  } else { content }
}

#let elec-table(rows, caption: none, accent: auto) = _ds-table(rows, (1fr, auto, auto, auto, auto, auto), ([Parameter], [Symbol], [Min], [Typ], [Max], [Unit]), caption: caption, accent: accent)

#let abs-max-table(rows, caption: none, accent: auto) = _ds-table(rows, (1fr, auto, auto, auto), ([Parameter], [Symbol], [Rating], [Unit]), alternating: false, caption: caption, accent: accent)

#let timing-table = elec-table

// Datasheet layout — technical product datasheet

#import "../utils/colors.typ": accent-palette, set-accent, get-accent
#import "../utils/typography.typ": font-sans
#import "../components/tables.typ": kv-table as _kv-table

#let default-logo = read("../assets/logo.pdf", encoding: none)

#let datasheet(
  title: none,
  subtitle: none,
  part-number: none,
  revision: none,
  date: datetime.today(),
  status: "Preliminary",
  key-specs: (),
  features: (),
  applications: (),
  logo: default-logo,
  company: "Benou",
  draft: false,
  accent: rgb("#2C5AA0"),
  lang: "en",
  body,
) = {
  let pal = accent-palette(accent)

  let watermark-bg = if draft {
    place(center + horizon,
      text(size: 72pt, fill: rgb(0, 0, 0, 8), weight: "bold",
        rotate(45deg, "DRAFT")))
  }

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
            if revision != none { text(size: 8pt)[ Rev. #revision] }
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
              if revision != none { text(size: 8pt)[ Rev. #revision] }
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
        text(size: 7pt, fill: luma(120))[#if status != none [#status | ]#date.display("[year]-[month]-[day]")],
        text(size: 7pt, fill: luma(120), company),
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

// Electrical characteristics table helper
#let elec-table(rows, caption: none, accent: auto) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)
  let header = ([Parameter], [Symbol], [Min], [Typ], [Max], [Unit])

  let content = {
    set text(size: 8pt)
    table(
      columns: (1fr, auto, auto, auto, auto, auto),
      stroke: 0.5pt + luma(180),
      inset: 4pt,
      fill: (_, row) => if row == 0 { pal.light } else if calc.rem(row, 2) == 0 { pal.tint } else { white },
      align: (left, center, center, center, center, center),
      ..header.map(h => table.cell(text(weight: "bold", h))),
      ..rows.map(row => row.map(cell => cell)).flatten(),
    )
  }

  if caption != none {
    figure(content, caption: caption, kind: table, supplement: [Table])
  } else { content }
}

// Absolute maximum ratings table helper
#let abs-max-table(rows, caption: none, accent: auto) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)
  let header = ([Parameter], [Symbol], [Rating], [Unit])

  let content = {
    set text(size: 8pt)
    table(
      columns: (1fr, auto, auto, auto),
      stroke: 0.5pt + luma(180),
      inset: 4pt,
      fill: (_, row) => if row == 0 { pal.light } else { white },
      align: (left, center, center, center),
      ..header.map(h => table.cell(text(weight: "bold", h))),
      ..rows.map(row => row.map(cell => cell)).flatten(),
    )
  }

  if caption != none {
    figure(content, caption: caption, kind: table, supplement: [Table])
  } else { content }
}

// Timing characteristics table helper
#let timing-table(rows, caption: none, accent: auto) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)
  let header = ([Parameter], [Symbol], [Min], [Typ], [Max], [Unit])

  let content = {
    set text(size: 8pt)
    table(
      columns: (1fr, auto, auto, auto, auto, auto),
      stroke: 0.5pt + luma(180),
      inset: 4pt,
      fill: (_, row) => if row == 0 { pal.light } else if calc.rem(row, 2) == 0 { pal.tint } else { white },
      align: (left, center, center, center, center, center),
      ..header.map(h => table.cell(text(weight: "bold", h))),
      ..rows.map(row => row.map(cell => cell)).flatten(),
    )
  }

  if caption != none {
    figure(content, caption: caption, kind: table, supplement: [Table])
  } else { content }
}

// Glossary and acronym management

#import "../utils/colors.typ": accent-palette, get-accent

#let _benou-glossary-entries = state("benou-glossary-entries", (:))
#let _benou-glossary-used = state("benou-glossary-used", (:))

#let glossary-entry(key, short, long, description: none) = {
  _benou-glossary-entries.update(entries => {
    entries.insert(key, (short: short, long: long, description: description))
    entries
  })
}

#let gls(key, long: auto, capitalize: false) = context {
  let entries = _benou-glossary-entries.final()
  if key not in entries {
    text(fill: red, weight: "bold")[?#key?]
    return
  }
  let entry = entries.at(key)
  let used = _benou-glossary-used.get()
  let is-first = key not in used

  let show-long = if long == auto { is-first } else { long }

  if show-long {
    let long-text = if type(entry.long) == str { entry.long } else { entry.long }
    let cap-text = if capitalize and type(long-text) == str {
      upper(long-text.first()) + long-text.slice(1)
    } else { long-text }
    [#cap-text (#entry.short)]
  } else {
    entry.short
  }

  if is-first {
    _benou-glossary-used.update(used => {
      used.insert(key, true)
      used
    })
  }
}

#let glspl(key, long: auto, capitalize: false) = context {
  let entries = _benou-glossary-entries.final()
  if key not in entries {
    text(fill: red, weight: "bold")[?#key?]
    return
  }
  let entry = entries.at(key)
  let used = _benou-glossary-used.get()
  let is-first = key not in used

  let show-long = if long == auto { is-first } else { long }

  if show-long {
    let long-text = if type(entry.long) == str { entry.long } else { entry.long }
    let cap-text = if capitalize and type(long-text) == str {
      upper(long-text.first()) + long-text.slice(1)
    } else { long-text }
    [#cap-text (#entry.short\s)]
  } else {
    [#entry.short\s]
  }

  if is-first {
    _benou-glossary-used.update(used => {
      used.insert(key, true)
      used
    })
  }
}

#let print-glossary(
  title: "Glossary",
  accent: auto,
  show-description: true,
  inset: 8pt,
) = context {
  let accent = if accent == auto { get-accent() } else { accent }
  let pal = accent-palette(accent)
  let entries = _benou-glossary-entries.final()

  if entries.len() == 0 { return }

  if title != none {
    heading(level: 2, title)
  }

  let keys = entries.keys().sorted()
  let cols = if show-description { 3 } else { 2 }
  let header = if show-description {
    (
      table.cell(fill: pal.light, text(fill: white, weight: "bold", "Acronym")),
      table.cell(fill: pal.light, text(fill: white, weight: "bold", "Full Form")),
      table.cell(fill: pal.light, text(fill: white, weight: "bold", "Description")),
    )
  } else {
    (
      table.cell(fill: pal.light, text(fill: white, weight: "bold", "Acronym")),
      table.cell(fill: pal.light, text(fill: white, weight: "bold", "Full Form")),
    )
  }

  let rows = ()
  for (i, key) in keys.enumerate() {
    let entry = entries.at(key)
    let bg = if calc.rem(i, 2) == 0 { pal.tint } else { white }
    rows.push(table.cell(fill: bg, text(weight: "bold", entry.short)))
    rows.push(table.cell(fill: bg, entry.long))
    if show-description {
      rows.push(table.cell(fill: bg, if entry.description != none { entry.description } else { [] }))
    }
  }

  table(
    columns: if show-description { (auto, 1fr, 1fr) } else { (auto, 1fr) },
    inset: inset,
    stroke: 0.5pt + pal.border,
    ..header,
    ..rows,
  )
}

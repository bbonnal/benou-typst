// Unified document-ID generation for all layouts

#let type-abbrevs = (
  "Technical Report": "TR",
  "General Announcement": "GA",
  "Engineering Policy": "EP",
  "Documentation": "DC",
  "Proposal": "PR",
  "Datasheet": "DS",
  "Weekly Report": "WR",
  "Invoice": "IN",
  "Quote": "QT",
  "Letter": "LT",
  "CV": "CV",
  "Presentation": "SL",
)

#let format-doc-id(
  doc-id: none,
  code: "BENOU",
  sequence: none,
  year: none,
  date: datetime.today(),
  doc-type: "Technical Report",
  revision: none,
) = {
  if doc-id != none {
    doc-id
  } else if sequence != none {
    let y = if year != none { str(year).slice(-2) } else { str(date.year()).slice(-2) }
    let seq-str = str(sequence)
    let seq = "0000".slice(0, calc.max(0, 4 - seq-str.len())) + seq-str
    let abbrev = type-abbrevs.at(doc-type, default: upper(str(doc-type).slice(0, 2)))
    let rev-text = if revision != none { "-R" + str(revision) } else { "" }
    code + "-" + y + "-" + seq + "-" + abbrev + rev-text
  }
}

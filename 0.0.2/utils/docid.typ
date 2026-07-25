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

// The ID is CODE-YY-UID-TYPE[-Rn]. The uid is a short random slug that
// `benou new` bakes into the source once, so a document born in its own
// repository is unique without any shared counter. No uid → no ID.
#let format-doc-id(
  code: "BENOU",
  uid: none,
  year: none,
  date: datetime.today(),
  doc-type: "Technical Report",
  revision: none,
) = {
  if uid != none {
    let y = if year != none { str(year).slice(-2) } else { str(date.year()).slice(-2) }
    let abbrev = type-abbrevs.at(doc-type, default: upper(str(doc-type).slice(0, 2)))
    let rev-text = if revision != none { "-R" + str(revision) } else { "" }
    code + "-" + y + "-" + upper(str(uid)) + "-" + abbrev + rev-text
  }
}

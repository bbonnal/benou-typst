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
// `benou new` writes to the document's .benou-id once, so a document born in
// its own repository is unique without any shared counter. No uid → no ID.
#let format-doc-id(
  code: "BENOU",
  uid: none,
  year: none,
  date: datetime.today(),
  doc-type: "Technical Report",
  abbrev: none,                       // frozen abbrev; else looked up from doc-type
  revision: none,
) = {
  if uid != none {
    let y = if year != none { str(year).slice(-2) } else { str(date.year()).slice(-2) }
    let ab = if abbrev != none {
      abbrev
    } else {
      type-abbrevs.at(doc-type, default: upper(str(doc-type).slice(0, 2)))
    }
    let rev-text = if revision != none { "-R" + str(revision) } else { "" }
    code + "-" + y + "-" + upper(str(uid)) + "-" + ab + rev-text
  }
}

// The frozen identity: the record `benou new` writes to the document's
// .benou-id, handed to the layout by the source itself —
//
//   #show: report.with(id: toml(".benou-id"), ...)
//
// so the ID fields live in exactly one place. The folder name, the file name
// and the printed ID all derive from that one record and cannot drift apart;
// `benou retype` is what changes it. Sources that pass the fields directly
// (id: none) still work — that is how the package examples and any pre-.benou-id
// document build.
#let resolve-identity(
  id,
  code: none,
  uid: none,
  year: none,
  doc-type: none,
  default-type: "Technical Report",   // the layout's own type, when nothing says otherwise
  type-field: "doc-type",             // what the layout calls it, for the error message
) = {
  if id == none {
    return (
      code: if code != none { code } else { "BENOU" },
      uid: uid,
      year: year,
      doc-type: if doc-type != none { doc-type } else { default-type },
      abbrev: none,
    )
  }
  if type(id) != dictionary {
    panic("id must be the document's frozen record — write `id: toml(\".benou-id\")`")
  }

  let merged = (
    code: id.at("code", default: "BENOU"),
    uid: id.at("uid", default: none),
    year: id.at("year", default: none),
    doc-type: id.at("type", default: default-type),
    abbrev: id.at("abbrev", default: none),
  )
  // A hand-edited copy of a frozen field is the drift the record exists to
  // prevent, so a conflicting value stops the build. Repeating the frozen
  // value verbatim is harmless and passes (int 26 and "26" count as equal).
  for (field, label, given) in (
    ("code", "code", code),
    ("uid", "uid", uid),
    ("year", "year", year),
    ("doc-type", type-field, doc-type),
  ) {
    if given == none { continue }
    let frozen = merged.at(field)
    if frozen == none {
      merged.insert(field, given)     // the record is silent on it — fill it in
    } else if str(given) != str(frozen) {
      panic(
        label + " is frozen in .benou-id (" + repr(frozen) + ") — remove it from "
          + "the source; to change the document's type, run `benou retype <type>`"
      )
    }
  }
  merged
}

// Unified document-ID generation for all layouts

#import "branding.typ": default-code

// Fallback abbreviations, for the legacy path only: a document scaffolded by
// `benou new` carries its own `abbrev` in .benou-id and format-doc-id prefers
// that, so this table never decides a modern document's ID. It is consulted
// only when a source spells its type out by hand (`doc-type: "Proposal"`) with
// no frozen record behind it. The list still has to agree with `doc_types()` in
// the `benou` CLI, which is what names the folder — but because the record wins
// for every scaffolded document, drift here can no longer make a PDF disagree
// with the directory it came from.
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

// Schema version of the .benou-id record this package understands. `benou new`
// stamps the same number into every record it writes. Bump both together when
// the field set changes, so an old package meeting a new record says so instead
// of silently reading it wrong.
#let record-version = 1

// Fields are joined with "-", so anything carrying a hyphen would make the ID
// impossible to split back apart. `benou new` only ever mints [0-9A-Z], but a
// hand-edited record can say anything.
#let _check-uid(uid) = {
  if str(uid).match(regex("^[0-9A-Za-z]+$")) == none {
    panic(
      "uid must be letters and digits only (got " + repr(uid) + ") — the ID "
        + "fields are joined with '-', so a uid containing one cannot be read back",
    )
  }
}

// The ID is CODE-YY-UID-TYPE[-Rn]. The uid is a short random slug that
// `benou new` writes to the document's .benou-id once, so a document born in
// its own repository is unique without any shared counter. No uid → no ID.
#let format-doc-id(
  code: default-code,
  uid: none,
  year: none,
  date: datetime.today(),
  doc-type: "Technical Report",
  abbrev: none,                       // frozen abbrev; else looked up from doc-type
  revision: none,
) = {
  if uid != none {
    _check-uid(uid)
    let y = if year != none { str(year).slice(-2) } else { str(date.year()).slice(-2) }
    let ab = if abbrev != none {
      abbrev
    } else {
      // Unknown type: initials of its first two characters, or the whole thing
      // when it is shorter than that (slicing past the end is an error).
      let name = str(doc-type)
      type-abbrevs.at(doc-type, default: upper(name.slice(0, calc.min(2, name.len()))))
    }
    let rev-text = if revision != none { "-R" + str(revision) } else { "" }
    code + "-" + y + "-" + upper(str(uid)) + "-" + ab + rev-text
  }
}

// Defaults applied only once the record and the source have agreed, so that
// "the record does not mention this field" stays distinguishable from "the
// record froze it to the default value" — the distinction the drift check below
// depends on.
#let _defaults(default-type) = (code: default-code, doc-type: default-type)

// A field the source may not contradict, with the advice to give when it does.
// Only the type has a command that changes it; the rest are minted once.
#let _frozen-fields = (
  ("code", "The code, uid and year are minted once by `benou new`."),
  ("uid", "The code, uid and year are minted once by `benou new`."),
  ("year", "The code, uid and year are minted once by `benou new`."),
  ("doc-type", "To change the document's type, run `benou retype <type>`."),
)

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
  let fallback = _defaults(default-type)

  if id == none {
    return (
      code: if code != none { code } else { fallback.code },
      uid: uid,
      year: year,
      doc-type: if doc-type != none { doc-type } else { fallback.doc-type },
      abbrev: none,
    )
  }
  if type(id) != dictionary {
    panic("id must be the document's frozen record — write `id: toml(\".benou-id\")`")
  }
  let written-by = int(str(id.at("version", default: record-version)))
  if written-by > record-version {
    panic(
      ".benou-id is a version-" + str(written-by) + " record and this benou "
        + "understands version " + str(record-version) + " — update the package",
    )
  }

  // `none` here means "the record is silent", never "the record says the
  // default": the defaults are filled in at the end, after the drift check.
  let merged = (
    code: id.at("code", default: none),
    uid: id.at("uid", default: none),
    year: id.at("year", default: none),
    doc-type: id.at("type", default: none),
    abbrev: id.at("abbrev", default: none),
  )

  // A hand-edited copy of a frozen field is the drift the record exists to
  // prevent, so a conflicting value stops the build. Repeating the frozen
  // value verbatim is harmless and passes (int 26 and "26" count as equal).
  for (field, remedy) in _frozen-fields {
    let given = (code: code, uid: uid, year: year, doc-type: doc-type).at(field)
    if given == none { continue }
    let frozen = merged.at(field)
    let label = if field == "doc-type" { type-field } else { field }
    if frozen == none {
      merged.insert(field, given)     // the record is silent on it — fill it in
    } else if str(given) != str(frozen) {
      panic(
        label + " is frozen in .benou-id (" + repr(frozen) + ") — remove `"
          + label + ":` from the source. " + remedy,
      )
    }
  }

  if merged.code == none { merged.insert("code", fallback.code) }
  if merged.doc-type == none { merged.insert("doc-type", fallback.doc-type) }
  merged
}

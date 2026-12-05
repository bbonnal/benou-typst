// The preamble every layout shares: resolve the frozen identity into a printed
// ID, resolve `date: auto` against git, and decide whether to stamp the build.
//
// Each of the five layouts used to carry its own copy of this — twelve near
// identical lines, which meant any change to the identity chain was a five-file
// edit. A layout now opens with:
//
//   let doc = doc-identity(id, code: code, uid: uid, year: year, ...)
//   set document(..doc-meta(title: ..., author: author, doc-id: doc.id))
//
// and reads doc.id, doc.date, doc.doc-type and doc.show-git from there.

#import "docid.typ": format-doc-id, resolve-identity
#import "versioning.typ": has-git, provenance-keywords, resolve-date

// Everything a layout needs to know about which document this is.
//
// `stamp-untracked` is the one place the layouts genuinely disagree: a report
// always prints a build stamp, falling back to a visible "untracked build"
// placeholder, because a report's footer is a provenance claim and a blank one
// would read as "no claim made". The shorter documents print a stamp only when
// there is a commit to cite, so an unstamped letter simply looks like a letter.
#let doc-identity(
  id,
  code: none,
  uid: none,
  year: none,
  doc-type: none,
  revision: none,
  date: auto,
  default-type: "Technical Report", // the layout's own type, when nothing says otherwise
  type-field: "doc-type",           // what the layout calls it, for the error message
  show-git: auto,
  stamp-untracked: false,
) = {
  let date = resolve-date(date)
  let ident = resolve-identity(
    id,
    code: code,
    uid: uid,
    year: year,
    doc-type: doc-type,
    default-type: default-type,
    type-field: type-field,
  )
  (
    id: format-doc-id(
      code: ident.code,
      uid: ident.uid,
      year: ident.year,
      date: date,
      doc-type: ident.doc-type,
      abbrev: ident.abbrev,
      revision: revision,
    ),
    date: date,
    doc-type: ident.doc-type,
    show-git: if show-git == auto { stamp-untracked or has-git } else { show-git },
  )
}

// One author, several authors, or none — as an array of strings, which is what
// `set document(author:)` takes. Passing an array used to yield *no* author at
// all: the old test was `type(author) == str`, and anything else fell to `()`.
// Content authors cannot reach PDF metadata (it is a string field), so they are
// dropped here and still print on the title page.
#let author-list(author) = {
  if author == none { () }
  else if type(author) == str { (author,) }
  else if type(author) == array { author.filter(a => type(a) == str) }
  else { () }
}

// PDF metadata, ready to spread into a layout's `set document(..)`.
// `keywords` are the document's own subject terms; the provenance terms
// (doc-ID, commit) are appended so `pdfinfo` recovers both from one field.
#let doc-meta(title: none, author: none, doc-id: none, keywords: ()) = (
  title: title,
  author: author-list(author),
  keywords: keywords + provenance-keywords(doc-id: doc-id),
)

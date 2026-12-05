#import "typography.typ": font-mono
#import "theme.typ": ink

#let git-info = (
  hash:   sys.inputs.at("git-hash",   default: none),
  short:  sys.inputs.at("git-short",  default: none),
  branch: sys.inputs.at("git-branch", default: none),
  dirty:  sys.inputs.at("git-dirty",  default: none) == "true",
  date:   sys.inputs.at("git-date",   default: none),
  tag:    sys.inputs.at("git-tag",    default: none),
)

#let has-git = git-info.short != none

// git dates arrive as "YYYY-MM-DD" (benou passes --date=short)
#let git-datetime = if git-info.date != none {
  let parts = git-info.date.split("-")
  if parts.len() == 3 {
    datetime(year: int(parts.at(0)), month: int(parts.at(1)), day: int(parts.at(2)))
  } else { none }
} else { none }

// Layouts default `date: auto`: the document's last-commit date when built
// through `benou`, today's date otherwise.
#let resolve-date(date) = {
  if date == auto {
    if git-datetime != none { git-datetime } else { datetime.today() }
  } else { date }
}

// PDF metadata keywords: doc-ID + full commit hash survive even if the
// visible stamp is hidden or cropped (recover with `pdfinfo`).
#let provenance-keywords(doc-id: none) = {
  let kws = ()
  if doc-id != none { kws.push(doc-id) }
  if git-info.hash != none {
    kws.push("git:" + git-info.hash + if git-info.dirty { "*" } else { "" })
  }
  if git-info.tag != none { kws.push("tag:" + git-info.tag) }
  kws
}

#let git-stamp(size: 7pt, color: ink.muted) = {
  if not has-git {
    // No commit behind this build (built outside `benou`, or outside a repo).
    // A visible placeholder where the hash belongs beats printing nothing.
    text(font: font-mono, size: size, fill: color)[untracked build]
  } else {
    let prefix = if git-info.tag != none { git-info.tag } else if git-info.branch != none { git-info.branch } else { none }
    let hash = git-info.short
    if git-info.dirty { hash = hash + "*" }
    let stamp = if prefix != none { prefix + "@" + hash } else { hash }
    if git-info.date != none { stamp = stamp + " " + git-info.date }
    text(font: font-mono, size: size, fill: color, stamp)
  }
}

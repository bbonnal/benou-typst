#import "typography.typ": font-mono

#let git-info = (
  hash:   sys.inputs.at("git-hash",   default: none),
  short:  sys.inputs.at("git-short",  default: none),
  branch: sys.inputs.at("git-branch", default: none),
  dirty:  sys.inputs.at("git-dirty",  default: none) == "true",
  date:   sys.inputs.at("git-date",   default: none),
  tag:    sys.inputs.at("git-tag",    default: none),
)

#let has-git = git-info.short != none

#let git-stamp(size: 7pt, color: luma(120)) = {
  if not has-git {
    text(size: size, fill: color)[DRAFT — untracked]
  } else {
    let prefix = if git-info.tag != none { git-info.tag } else if git-info.branch != none { git-info.branch } else { none }
    let hash = git-info.short
    if git-info.dirty { hash = hash + "*" }
    let stamp = if prefix != none { prefix + "@" + hash } else { hash }
    if git-info.date != none { stamp = stamp + " " + git-info.date }
    text(font: font-mono, size: size, fill: color, stamp)
  }
}

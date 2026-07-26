#!/usr/bin/env bash
# Smoke test for the benou CLI + package provenance features.
# Run from anywhere: tests/smoke.sh — needs git, typst, pdftotext, pdfinfo.
# Exercises the checked-out ./benou (not whatever is on PATH).

set -euo pipefail

ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
BENOU="$ROOT/benou"

for tool in git typst pdftotext pdfinfo; do
  command -v "$tool" >/dev/null || { echo "smoke: missing $tool" >&2; exit 1; }
done

WORK=$(mktemp -d "${TMPDIR:-/tmp}/benou-smoke.XXXXXX")
trap 'rm -rf "$WORK"' EXIT

# Identity for commits benou makes itself (auto-init outside a repo).
export GIT_AUTHOR_NAME="Smoke Test" GIT_AUTHOR_EMAIL=s@t
export GIT_COMMITTER_NAME="Smoke Test" GIT_COMMITTER_EMAIL=s@t

pass=0
ok()   { pass=$((pass + 1)); echo "  ok: $*"; }
fail() { echo "FAIL: $*" >&2; exit 1; }

# Each document directory is named <slug>-<name>/ with a random slug, so the
# tests can't hardcode the path — capture it from the "created …" line. Inside
# a <slug>-<name>/ directory the source file is <slug>-<name>.typ (dir == stem),
# so "$d/$d.typ" and "$d/out/$d.pdf" address a captured doc "$d".
newdoc() { "$BENOU" new "$@" | sed -n 's|^benou: created \([^/]*\)/.*|\1|p'; }

# --- fixture: a docs repo with two documents committed on different days ----
cd "$WORK" && mkdir repo && cd repo
git init -q && git config user.name "Smoke Test" && git config user.email s@t
ra=$(newdoc report a)
[ -n "$ra" ] && [ -f "$ra/$ra.typ" ] || fail "scaffold did not create <slug>-a/<slug>-a.typ"
[ -d "$ra/assets/figures" ] && [ -d "$ra/assets/data" ] \
  && [ -f "$ra/assets/bib/refs.yml" ] && [ -d "$ra/assets/bib/papers" ] \
  || fail "report scaffold is missing the assets tree"
grep -qx 'out/' "$ra/.gitignore" || fail "out/ not gitignored by the scaffold"
[ ! -e "$ra/.git" ] || fail "new nested a git repo inside an existing one"
[ ! -e "$ra/CLAUDE.md" ] || fail "scaffold generated a CLAUDE.md (docs are hand-written: MANUAL.md)"
grep -qE 'uid: "[0-9A-Z]{6}"' "$ra/$ra.typ" || fail "scaffold did not bake a uid into the source"
ok "new: document directory (source, role-split assets, out/ ignored, baked uid)"

# Slugs make each scaffold unique: the same name twice yields two directories,
# never an overwrite (the [ ! -e ] guard only fires on a slug collision).
rb=$(newdoc report a)
[ -n "$rb" ] && [ "$rb" != "$ra" ] && [ -d "$ra" ] && [ -d "$rb" ] \
  || fail "same name twice did not yield two distinct slug directories"
rm -rf "$rb"
ok "new: same name twice → distinct slug directories (no collision)"

# -c/--code sets the ID prefix on both the folder name and the baked source.
rc=$(newdoc -c ACME report priced)
case "$rc" in ACME-26-*-TR-priced) ;; *) fail "-c did not prefix the folder (got '$rc')" ;; esac
grep -q 'code: "ACME"' "$rc/$rc.typ" || fail "-c did not bake code into the source"
"$BENOU" new -c "AC-ME" report bad >/dev/null 2>&1 && fail "accepted a code with a hyphen"
rm -rf "$rc"
ok "new: -c CODE sets the ID prefix (folder + source); rejects non-alphanumeric"

printf '*.pdf\n' > .gitignore
git add -A
GIT_COMMITTER_DATE="2026-06-01T10:00:00" git commit -qm one --date=2026-06-01T10:00:00
lb=$(newdoc letter b)
[ -f "$lb/$lb.typ" ] && [ ! -d "$lb/assets/bib" ] || fail "letter scaffold should be lean (assets/ + out/ only)"
ok "new: lean scaffold for letter/cv/invoice"
git add "$lb"
GIT_COMMITTER_DATE="2026-06-20T10:00:00" git commit -qm two --date=2026-06-20T10:00:00

# --- provenance --------------------------------------------------------------
"$BENOU" compile "$ra/$ra.typ" >/dev/null
[ -f "$ra/out/$ra.pdf" ] || fail "output did not land in out/"
short=$(git rev-parse --short HEAD) full=$(git rev-parse HEAD)
pdftotext "$ra/out/$ra.pdf" - | grep -q "$short" || fail "footer stamp missing"
ok "compile: footer stamp carries HEAD, PDF lands in out/"
pdftotext -f 1 -l 1 "$ra/out/$ra.pdf" - | grep -q "01/06/2026" || fail "per-file date wrong (want a.typ's commit date, 01/06/2026)"
"$BENOU" compile "$lb/$lb.typ" >/dev/null
pdftotext "$lb/out/$lb.pdf" - | grep -q "June 20, 2026" || fail "per-file date wrong for second doc"
ok "date auto: each document prints its own last-commit date"
pdfinfo "$ra/out/$ra.pdf" | grep -q "git:$full" || fail "full hash missing from PDF keywords"
ok "metadata: full hash in PDF keywords"

# no-arg build: inside the document directory, the input and out/ are implied
rm "$ra/out/$ra.pdf"
(cd "$ra" && "$BENOU" compile >/dev/null)
[ -f "$ra/out/$ra.pdf" ] || fail "bare compile inside the directory did not write out/"
ok "compile: no file argument needed inside a document directory"

# --- reproducibility ---------------------------------------------------------
"$BENOU" compile "$ra/$ra.typ" o1.pdf >/dev/null && "$BENOU" compile "$ra/$ra.typ" o2.pdf >/dev/null
[ "$(sha256sum < o1.pdf)" = "$(sha256sum < o2.pdf)" ] || fail "same commit did not give identical PDFs"
ok "reproducible: same commit, identical sha256 (explicit output respected)"

# --- dirty detection ---------------------------------------------------------
echo "// touch" >> "$ra/$ra.typ"
"$BENOU" compile "$ra/$ra.typ" >/dev/null
pdftotext "$ra/out/$ra.pdf" - | grep -q "$short\*" || fail "modified tracked file not flagged dirty"
ok "dirty: tracked modification shows hash*"
git checkout -q "$ra/$ra.typ"

echo asset > image.png             # untracked input asset
"$BENOU" compile "$ra/$ra.typ" >/dev/null
pdftotext "$ra/out/$ra.pdf" - | grep -q "$short\*" || fail "untracked input not flagged dirty"
ok "dirty: untracked input counts"
rm image.png

"$BENOU" compile "$ra/$ra.typ" >/dev/null  # own output lives in ignored out/
if pdftotext "$ra/out/$ra.pdf" - | grep -q "$short\*"; then
  fail "own output / ignored PDFs wrongly flagged dirty"
fi
ok "dirty: own output + ignored PDFs stay clean"

# substring regression: an untracked "data.pdf" shares a substring with the
# output name and must NOT be swallowed by the output filter.
# (*.pdf is gitignored here, so use git add -f to make porcelain see it.)
echo x > data.pdf && git add -f data.pdf
"$BENOU" compile "$ra/$ra.typ" >/dev/null
pdftotext "$ra/out/$ra.pdf" - | grep -q "$short\*" || fail "file sharing a substring with the output was swallowed by the dirty filter"
ok "dirty: exact-path output filter (substring regression)"
git rm -qf --cached data.pdf && rm data.pdf

# --- release guards ----------------------------------------------------------
echo "// dirty" >> "$ra/$ra.typ"
"$BENOU" release "$ra/$ra.typ" >/dev/null 2>&1 && fail "release accepted a dirty tree"
ok "release: refuses dirty tree"
git checkout -q "$ra/$ra.typ"
"$BENOU" release "$ra/$ra.typ" >/dev/null 2>&1 && fail "release accepted untagged HEAD"
ok "release: refuses untagged HEAD"
"$BENOU" release --allow-untagged "$ra/$ra.typ" >/dev/null 2>&1 || fail "--allow-untagged did not work"
git tag smoke-v1
"$BENOU" release "$ra/$ra.typ" >/dev/null 2>&1 || fail "release refused a clean tagged tree"
ok "release: clean + tagged passes (and --allow-untagged works)"
[ -f "$ra/out/$ra-smoke-v1.pdf" ] || fail "release did not write the tag-stamped out/<name>-<tag>.pdf"
ok "release: artifact named out/<name>-<tag>.pdf"

# hermetic: two release builds identical, no font warnings
w=$("$BENOU" release "$ra/$ra.typ" 2>&1 >/dev/null | grep -i "warning" || true)
[ -z "$w" ] || fail "release build warned: $w"
ok "release: hermetic build is warning-free"

# --- scaffolding outside git: auto-init, then the no-git fallback ------------
mkdir "$WORK/plain" && cd "$WORK/plain"
iv=$(newdoc invoice)
[ -d "$iv/.git" ] || fail "new outside a repo did not git init"
[ "$(git -C "$iv" rev-list --count HEAD)" = 1 ] || fail "auto-init did not make the initial commit"
ok "new: initializes a repo (+ initial commit) outside git"
cd "$iv"
"$BENOU" compile >/dev/null
pdftotext "out/$iv.pdf" - | grep -qE "@[0-9a-f]{7}" || fail "auto-initialized document built unstamped"
ok "new: provenance works from the first build"

rm -rf .git
"$BENOU" compile >/dev/null
pdftotext "out/$iv.pdf" - | grep -qE "@[0-9a-f]{7}" && fail "stamp appeared outside git"
ok "no-git: builds cleanly without a stamp"

# --- manual ------------------------------------------------------------------
[ "$("$BENOU" manual --path)" = "$ROOT/MANUAL.md" ] || fail "benou manual --path wrong"
"$BENOU" manual >/dev/null 2>&1 || fail "benou manual errored"
ok "manual: resolves MANUAL.md at the package root"

# --- package examples through the CLI ---------------------------------------
cd "$ROOT"
for f in "$ROOT"/0.0.2/examples/*.typ; do
  "$BENOU" compile --root "$ROOT/0.0.2" "$f" "$WORK/$(basename "${f%.typ}").pdf" >/dev/null 2>&1 \
    || fail "example did not compile: $f"
done
ok "examples: all compile through the CLI"

# --- icon aliases ------------------------------------------------------------
# Every alias in components/icons.typ must still name a glyph the vendored font
# actually has. icon() panics on a name it cannot resolve, so rendering the
# whole set is the check — this is what catches a typo after someone swaps an
# icon for a different nf- name off the Nerd Fonts cheat sheet.
cat > "$WORK/icons.typ" <<'TYP'
#import "@local/benou:0.0.2": icon, icons
#set page(width: auto, height: auto)
#icons.keys().map(icon).join(" ")
TYP
typst compile --font-path "$ROOT/fonts" "$WORK/icons.typ" "$WORK/icons.pdf" >/dev/null 2>&1 \
  || fail "an icon alias does not resolve to a glyph in the vendored font"
ok "icons: every alias resolves"

echo "smoke: all $pass checks passed"

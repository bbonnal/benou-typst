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

# --- fixture: a docs repo with two documents committed on different days ----
cd "$WORK" && mkdir repo && cd repo
git init -q && git config user.name "Smoke Test" && git config user.email s@t
"$BENOU" new report a >/dev/null
[ -f report-a/a.typ ] || fail "scaffold did not create report-a/a.typ"
[ -d report-a/assets/figures ] && [ -d report-a/assets/data ] \
  && [ -f report-a/assets/bib/refs.yml ] && [ -d report-a/assets/bib/papers ] \
  || fail "report scaffold is missing the assets tree"
grep -qx 'out/' report-a/.gitignore || fail "out/ not gitignored by the scaffold"
[ ! -e report-a/.git ] || fail "new nested a git repo inside an existing one"
[ ! -e report-a/CLAUDE.md ] || fail "scaffold generated a CLAUDE.md (docs are hand-written: MANUAL.md)"
ok "new: document directory (source, role-split assets, out/ ignored, no generated docs)"
"$BENOU" new report a >/dev/null 2>&1 && fail "new overwrote an existing directory"
ok "new: refuses to overwrite"

printf '*.pdf\n' > .gitignore
git add -A
GIT_COMMITTER_DATE="2026-06-01T10:00:00" git commit -qm one --date=2026-06-01T10:00:00
"$BENOU" new letter b >/dev/null
[ -f letter-b/b.typ ] && [ ! -d letter-b/assets/bib ] || fail "letter scaffold should be lean (assets/ + out/ only)"
ok "new: lean scaffold for letter/cv/invoice"
git add letter-b
GIT_COMMITTER_DATE="2026-06-20T10:00:00" git commit -qm two --date=2026-06-20T10:00:00

# --- provenance --------------------------------------------------------------
"$BENOU" compile report-a/a.typ >/dev/null
[ -f report-a/out/a.pdf ] || fail "output did not land in out/"
short=$(git rev-parse --short HEAD) full=$(git rev-parse HEAD)
pdftotext report-a/out/a.pdf - | grep -q "$short" || fail "footer stamp missing"
ok "compile: footer stamp carries HEAD, PDF lands in out/"
pdftotext -f 1 -l 1 report-a/out/a.pdf - | grep -q "01/06/2026" || fail "per-file date wrong (want a.typ's commit date, 01/06/2026)"
"$BENOU" compile letter-b/b.typ >/dev/null
pdftotext letter-b/out/b.pdf - | grep -q "June 20, 2026" || fail "per-file date wrong for second doc"
ok "date auto: each document prints its own last-commit date"
pdfinfo report-a/out/a.pdf | grep -q "git:$full" || fail "full hash missing from PDF keywords"
ok "metadata: full hash in PDF keywords"

# no-arg build: inside the document directory, the input and out/ are implied
rm report-a/out/a.pdf
(cd report-a && "$BENOU" compile >/dev/null)
[ -f report-a/out/a.pdf ] || fail "bare compile inside the directory did not write out/a.pdf"
ok "compile: no file argument needed inside a document directory"

# --- reproducibility ---------------------------------------------------------
"$BENOU" compile report-a/a.typ o1.pdf >/dev/null && "$BENOU" compile report-a/a.typ o2.pdf >/dev/null
[ "$(sha256sum < o1.pdf)" = "$(sha256sum < o2.pdf)" ] || fail "same commit did not give identical PDFs"
ok "reproducible: same commit, identical sha256 (explicit output respected)"

# --- dirty detection ---------------------------------------------------------
echo "// touch" >> report-a/a.typ
"$BENOU" compile report-a/a.typ >/dev/null
pdftotext report-a/out/a.pdf - | grep -q "$short\*" || fail "modified tracked file not flagged dirty"
ok "dirty: tracked modification shows hash*"
git checkout -q report-a/a.typ

echo asset > image.png             # untracked input asset
"$BENOU" compile report-a/a.typ >/dev/null
pdftotext report-a/out/a.pdf - | grep -q "$short\*" || fail "untracked input not flagged dirty"
ok "dirty: untracked input counts"
rm image.png

"$BENOU" compile report-a/a.typ >/dev/null  # own output lives in ignored out/
if pdftotext report-a/out/a.pdf - | grep -q "$short\*"; then
  fail "own output / ignored PDFs wrongly flagged dirty"
fi
ok "dirty: own output + ignored PDFs stay clean"

# substring regression: an untracked "data.pdf" shares a substring with the
# output name and must NOT be swallowed by the output filter.
# (*.pdf is gitignored here, so use git add -f to make porcelain see it.)
echo x > data.pdf && git add -f data.pdf
"$BENOU" compile report-a/a.typ >/dev/null
pdftotext report-a/out/a.pdf - | grep -q "$short\*" || fail "file sharing a substring with the output was swallowed by the dirty filter"
ok "dirty: exact-path output filter (substring regression)"
git rm -qf --cached data.pdf && rm data.pdf

# --- release guards ----------------------------------------------------------
echo "// dirty" >> report-a/a.typ
"$BENOU" release report-a/a.typ >/dev/null 2>&1 && fail "release accepted a dirty tree"
ok "release: refuses dirty tree"
git checkout -q report-a/a.typ
"$BENOU" release report-a/a.typ >/dev/null 2>&1 && fail "release accepted untagged HEAD"
ok "release: refuses untagged HEAD"
"$BENOU" release --allow-untagged report-a/a.typ >/dev/null 2>&1 || fail "--allow-untagged did not work"
git tag smoke-v1
"$BENOU" release report-a/a.typ >/dev/null 2>&1 || fail "release refused a clean tagged tree"
ok "release: clean + tagged passes (and --allow-untagged works)"
[ -f report-a/out/a-smoke-v1.pdf ] || fail "release did not write the tag-stamped out/a-smoke-v1.pdf"
ok "release: artifact named out/<name>-<tag>.pdf"

# hermetic: two release builds identical, no font warnings
w=$("$BENOU" release report-a/a.typ 2>&1 >/dev/null | grep -i "warning" || true)
[ -z "$w" ] || fail "release build warned: $w"
ok "release: hermetic build is warning-free"

# --- scaffolding outside git: auto-init, then the no-git fallback ------------
mkdir "$WORK/plain" && cd "$WORK/plain"
"$BENOU" new invoice >/dev/null
[ -d invoice/.git ] || fail "new outside a repo did not git init"
[ "$(git -C invoice rev-list --count HEAD)" = 1 ] || fail "auto-init did not make the initial commit"
ok "new: initializes a repo (+ initial commit) outside git"
cd invoice
"$BENOU" compile >/dev/null
pdftotext out/invoice.pdf - | grep -qE "@[0-9a-f]{7}" || fail "auto-initialized document built unstamped"
ok "new: provenance works from the first build"

rm -rf .git
"$BENOU" compile >/dev/null
pdftotext out/invoice.pdf - | grep -qE "@[0-9a-f]{7}" && fail "stamp appeared outside git"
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

echo "smoke: all $pass checks passed"

#!/usr/bin/env bash
# Smoke test for nf-icons-search.
# Run from anywhere: tests/icons-search.sh — needs python3, fzf, typst, pdfinfo.
# Exercises the checked-out ./nf-icons-search (not whatever is on PATH).
#
# The pickers and the PDF viewer are replaced by stubs earlier on PATH, so the
# whole flow runs — selection, cancellation, clipboard, sheet — without opening
# a single window. That is what catches the set -e aborts and quoting bugs a
# syntax check cannot see.

set -euo pipefail

ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
TOOL="$ROOT/nf-icons-search"

for tool in python3 fzf typst pdfinfo; do
  command -v "$tool" >/dev/null || { echo "icons-search: missing $tool" >&2; exit 1; }
done

WORK=$(mktemp -d "${TMPDIR:-/tmp}/nf-icons-test.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/bin"

pass=0
ok()   { pass=$((pass + 1)); echo "  ok: $*"; }
fail() { echo "FAIL: $*" >&2; exit 1; }

# --- stubs -------------------------------------------------------------------
# fzf wears two hats here: the tool shells out to `fzf --filter` for --list and
# --sheet, so the stub has to keep doing the real matching and only fake the
# interactive picker. STUB_PICK = names to "select" (unset = user pressed
# Escape); STUB_KEY = the key that accepted, which real fzf reports on the first
# line whenever --expect is passed (empty there for a plain enter).
cat > "$WORK/bin/fzf" <<'EOF'
#!/usr/bin/env bash
for a in "$@"; do
  case "$a" in --filter=*) exec /usr/bin/fzf "$@" ;; esac
done
[ -n "${STUB_PICK:-}" ] || exit 1
for a in "$@"; do
  case "$a" in --expect=*) printf '%s\n' "${STUB_KEY:-}"; break ;; esac
done
awk -F'\t' -v names="$STUB_PICK" 'BEGIN { n = split(names, w, " ") }
  { for (i = 1; i <= n; i++) if ($2 == w[i]) print }'
EOF

cat > "$WORK/bin/fuzzel" <<'EOF'
#!/usr/bin/env bash
case "${1:-}" in --help) echo "  --accept-nth=N|FMT  --with-nth=N|FMT"; exit 0 ;; esac
[ -n "${STUB_PICK:-}" ] || exit 1
awk -F'\t' -v names="$STUB_PICK" 'BEGIN { n = split(names, w, " ") }
  { for (i = 1; i <= n; i++) if ($2 == w[i]) print $2 }'
EOF

cat > "$WORK/bin/wl-copy" <<'EOF'
#!/usr/bin/env bash
cat > "$STUB_CLIP"
EOF

for c in zathura xdg-open systemd-run setsid; do
  printf '#!/usr/bin/env bash\nprintf "%s %%s\\n" "$*" >> "$STUB_VIEWER"\n' "$c" > "$WORK/bin/$c"
done
chmod +x "$WORK"/bin/*

export STUB_CLIP="$WORK/clipboard" STUB_VIEWER="$WORK/viewer.log"
: > "$STUB_CLIP"; : > "$STUB_VIEWER"
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-test}"   # so the copy path runs
export XDG_CACHE_HOME="$WORK/cache"
run() { PATH="$WORK/bin:$PATH" "$TOOL" "$@"; }

# `run … | grep -q` would be a flaky test, not a strict one: grep -q exits at
# the first hit, the tool takes a SIGPIPE, and pipefail turns a *passing* case
# into a failure whenever the writer loses that race. So: capture, then grep.
saw()   { local pat="$1"; shift; run "$@" > "$WORK/o"; grep -q -- "$pat" "$WORK/o"; }
unsaw() { local pat="$1"; shift; run "$@" > "$WORK/o"; ! grep -q -- "$pat" "$WORK/o"; }

# --- the index ---------------------------------------------------------------
bash -n "$TOOL" || fail "bash -n"
ok "bash -n"

run --list --name > "$WORK/names"
count=$(wc -l < "$WORK/names")
[ "$count" -gt 10000 ] || fail "index has only $count rows"
[ "$(sort -u "$WORK/names" | wc -l)" -eq "$count" ] || fail "duplicate names in the index"
grep -q '^nf-md-alert_outline$' "$WORK/names" || fail "nf-md-alert_outline missing"
ok "index: $count uniquely named glyphs"

# The house set is read out of the alias table in components/icons.typ, so a
# new alias there turns up here without this tool being touched.
aliases=$(run --list --aliases | wc -l)
[ "$aliases" -gt 50 ] || fail "only $aliases aliased rows — is the icons.typ table being read?"
saw '= warning' --list --aliases || fail "the warning alias is not shown"
ok "aliases: $aliases rows carry a benou alias"

# --- what the whole thing is for: a concept word finds the right glyph -------
first() { run --list --name "$@" | head -1; }
[ "$(first warning)" = nf-md-alert_outline ] || fail "warning -> $(first warning)"
[ "$(first search)" = nf-md-magnify ] || fail "search -> $(first search)"
[ "$(first settings)" = nf-md-cog_outline ] || fail "settings -> $(first settings)"
[ "$(first invoice)" = nf-md-receipt_outline ] || fail "invoice -> $(first invoice)"
ok "synonyms: warning/search/settings/invoice all land on the house icon"

# scale_balance means "legal"; white_balance must not inherit it (bigram keys).
[ "$(first legal)" = nf-md-scale_balance ] || fail "legal -> $(first legal)"
unsaw white_balance --list --name legal || fail "white_balance matched 'legal'"
ok "synonyms: two-token keys stay off unrelated glyphs"

# Several words must all match, in any order.
saw '^nf-md-arrow_left_circle_outline$' --list --name outline arrow left \
  || fail "multi-word query missed arrow_left_circle_outline"
ok "query: every word has to match"

# --- the glyph, for everything that is not Typst -----------------------------
run --list --glyph > "$WORK/glyphs"
[ "$(wc -l < "$WORK/glyphs")" -eq "$count" ] || fail "one glyph per name is not what --glyph printed"
[ "$(run --list --glyph warning | head -1)" = "$(printf '\U000F002A')" ] \
  || fail "warning's glyph is not U+F002A"
# Every row must carry a character: an index that lost the column would hand
# back a column of empties, and emit() would refuse every pick.
[ "$(grep -c '^$' "$WORK/glyphs" || true)" -eq 0 ] || fail "some rows have no glyph"
ok "glyph: $count characters, one per name"

# What a pick *should* copy, taken by line number out of the two listings —
# they are the same index in the same order, so this checks that alignment too.
glyph_of() {
  awk -v n="$1" 'NR == FNR { if ($0 == n) want = FNR; next } FNR == want' \
    "$WORK/names" "$WORK/glyphs"
}

# --- the preview pane --------------------------------------------------------
# An empty aliases column is the last field on purpose: read with IFS=tab folds
# a run of tabs, so an empty column in the middle would shift the rest.
aliased=$(printf 'X  nf-md-alert_outline = warning\tnf-md-alert_outline\tU+F002A\t870\tMaterial Design\t\U000F002A\twarning')
plain=$(printf 'Y  nf-md-gavel legal\tnf-md-gavel\tU+F029B\t832\tMaterial Design\t\U000F029B\t')
saw '#icon("warning")' --detail "$aliased" || fail "preview lost the alias"
saw '0.870 em' --detail "$aliased" || fail "preview lost the ink width"
saw "$(printf '\U000F002A')" --detail "$aliased" || fail "preview lost the glyph"
saw 'U+F029B' --detail "$plain" || fail "preview mis-parsed a row with no alias"
unsaw 'alias' --detail "$plain" || fail "preview invented an alias"
saw 'ctrl-y' --detail "$plain" || fail "preview does not mention the glyph key"
ok "preview: parses both row shapes"

# --- picking -----------------------------------------------------------------
out=$(STUB_PICK=nf-md-git run --fzf)
[ "$out" = '#icon("nf-md-git")' ] || fail "fzf pick emitted '$out'"
[ "$(cat "$STUB_CLIP")" = '#icon("nf-md-git")' ] || fail "clipboard got '$(cat "$STUB_CLIP")'"
ok "fzf: pick emits the call and copies it"

out=$(STUB_PICK=nf-md-git run --fzf --name)
[ "$out" = nf-md-git ] || fail "--name emitted '$out'"
ok "fzf: --name emits the bare glyph name"

out=$(STUB_PICK="nf-md-git nf-md-check" run --fzf | tr '\n' ' ')
[ "$out" = '#icon("nf-md-check") #icon("nf-md-git") ' ] || fail "multi-select emitted '$out'"
ok "fzf: multi-select emits one call per icon"

# The glyph, the point of which is pasting it outside Typst: --glyph up front,
# or ctrl-y at the moment of picking (real fzf reports the key via --expect).
git_glyph=$(glyph_of nf-md-git)
[ -n "$git_glyph" ] || fail "no glyph listed for nf-md-git"
out=$(STUB_PICK=nf-md-git run --fzf --glyph)
[ "$out" = "$git_glyph" ] || fail "--glyph emitted '$out'"
[ "$(cat "$STUB_CLIP")" = "$git_glyph" ] || fail "the glyph did not reach the clipboard"
out=$(STUB_PICK=nf-md-git STUB_KEY=ctrl-y run --fzf)
[ "$out" = "$git_glyph" ] || fail "ctrl-y emitted '$out', not the glyph"
ok "fzf: --glyph and ctrl-y both paste the character itself"

# Newline-separated glyphs would break every config file they are pasted into.
check_glyph=$(glyph_of nf-md-check)
out=$(STUB_PICK="nf-md-git nf-md-check" run --fzf --glyph)
[ "$out" = "$check_glyph$git_glyph" ] || fail "marked glyphs emitted '$out'"
[ "$(wc -l < "$STUB_CLIP")" -eq 0 ] || fail "the clipboard glyphs carry a newline"
ok "fzf: several marked glyphs paste as one string"

out=$(run --fzf 2>/dev/null || echo TOOL-FAILED)     # STUB_PICK unset = Escape
[ -z "$out" ] || fail "cancelling produced '$out'"
run --fzf >/dev/null 2>&1 || fail "cancelling exited non-zero"
ok "fzf: Escape is a clean, silent exit"

out=$(STUB_PICK=nf-md-leaf run --fuzzel 2>/dev/null)
[ "$out" = '#icon("nf-md-leaf")' ] || fail "fuzzel pick emitted '$out'"
run --fuzzel >/dev/null 2>&1 || fail "cancelling fuzzel exited non-zero"
ok "fuzzel: pick and cancel both behave"

# The desktop picker needs fuzzel ≥ 1.11; an older one must say so, not
# silently hand back a whole tab-separated line.
cat > "$WORK/bin/fuzzel" <<'EOF'
#!/usr/bin/env bash
case "${1:-}" in --help) echo "  --dmenu  --index"; exit 0 ;; esac
echo "should not get here"
EOF
chmod +x "$WORK/bin/fuzzel"
if err=$(STUB_PICK=x run --fuzzel 2>&1); then fail "an old fuzzel was accepted"; fi
case "$err" in *"too old"*) ;; *) fail "unhelpful error for an old fuzzel: $err" ;; esac
ok "fuzzel: too-old fuzzel is reported, not worked around"

# --- the contact sheet -------------------------------------------------------
run --sheet warning >/dev/null 2>&1 || fail "--sheet warning failed"
pdf="$XDG_CACHE_HOME/nf-icons-search/sheet.pdf"
[ -s "$pdf" ] || fail "no sheet at $pdf"
pages=$(pdfinfo "$pdf" | sed -n 's/^Pages: *//p')
[ "${pages:-0}" -ge 1 ] || fail "sheet has no pages"
grep -q "zathura .*sheet.pdf" "$STUB_VIEWER" || fail "the sheet was not opened"
ok "sheet: $pages pages compiled with the real icon(), then opened"

# A sheet of one icon still has to be a valid document, and a query that
# matches nothing must fail loudly rather than compile an empty page.
run --sheet nf-md-leaf >/dev/null 2>&1 || fail "--sheet on a single name failed"
if err=$(run --sheet zzzznotanicon 2>&1); then fail "an empty sheet was compiled"; fi
case "$err" in *"no icon matches"*) ;; *) fail "unhelpful empty-match error: $err" ;; esac
ok "sheet: one match compiles, no match is an error"

# --- odds and ends -----------------------------------------------------------
saw 'nf-icons-search' --help || fail "--help printed nothing useful"
if err=$(run --nonsense 2>&1); then fail "an unknown flag was accepted"; fi
case "$err" in *"unknown flag"*) ;; *) fail "unhelpful unknown-flag error: $err" ;; esac
ok "cli: --help works, an unknown flag is refused"

# No temp files may outlive the run — the EXIT trap owns every one of them.
before=$(find "${TMPDIR:-/tmp}" -maxdepth 1 -name 'nf-icons.*' 2>/dev/null | wc -l)
STUB_PICK=nf-md-git run --fzf >/dev/null
after=$(find "${TMPDIR:-/tmp}" -maxdepth 1 -name 'nf-icons.*' 2>/dev/null | wc -l)
[ "$before" -eq "$after" ] || fail "the run leaked $((after - before)) temp files"
ok "cleanup: no temp files left behind"

echo "icons-search: $pass checks passed"

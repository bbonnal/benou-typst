#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_DIR="$SCRIPT_DIR/0.0.2"
EXAMPLES_DIR="$PKG_DIR/examples"
TMPDIR=$(mktemp -d "${TMPDIR:-/tmp}/benou-preview.XXXXXX")
HTML_OUT="/tmp/benou-preview.html"

trap 'rm -rf "$TMPDIR"' EXIT

layout_name() {
    local b
    b=$(basename "$1" .typ)
    echo "${b#example-}"
}

html_escape() {
    local s="$1"
    s="${s//&/&amp;}"
    s="${s//</&lt;}"
    s="${s//>/&gt;}"
    echo "$s"
}

mapfile -t examples < <(find "$EXAMPLES_DIR" -maxdepth 1 -name 'example-*.typ' -type f | sort)
if (( ${#examples[@]} == 0 )); then
    echo "Error: no example-*.typ files found in $EXAMPLES_DIR" >&2
    exit 1
fi

echo "Compiling ${#examples[@]} examples to SVG..."

declare -A pids
for typ_file in "${examples[@]}"; do
    name=$(layout_name "$typ_file")
    mkdir -p "$TMPDIR/$name"
    (
        typst compile --root "$PKG_DIR" --format svg \
            "$typ_file" "$TMPDIR/$name/{p}.svg" 2>"$TMPDIR/$name.err"
    ) &
    pids["$name"]=$!
done

declare -A results
ok_count=0
fail_count=0
for name in "${!pids[@]}"; do
    if wait "${pids[$name]}"; then
        results["$name"]="ok"
        ok_count=$((ok_count + 1))
    else
        results["$name"]=$(cat "$TMPDIR/$name.err" 2>/dev/null || echo "Unknown error")
        fail_count=$((fail_count + 1))
    fi
done

echo "Compiled: $ok_count ok, $fail_count failed"

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

{
    cat <<HEADER
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Benou Preview — $TIMESTAMP</title>
<style>
  * { margin: 0; padding: 0; box-sizing: border-box; }
  body {
    font-family: -apple-system, "Segoe UI", Roboto, sans-serif;
    background: #1a1a2e;
    color: #e0e0e0;
    padding: 24px;
  }
  h1 { text-align: center; margin-bottom: 6px; font-size: 1.3rem; color: #fff; }
  .meta { text-align: center; color: #888; font-size: 0.82rem; margin-bottom: 24px; }
  .row {
    display: flex;
    align-items: flex-start;
    margin-bottom: 16px;
    background: #16213e;
    border-radius: 8px;
    overflow: hidden;
    box-shadow: 0 2px 8px rgba(0,0,0,0.3);
  }
  .row .label {
    width: 130px;
    flex-shrink: 0;
    padding: 14px;
    font-weight: 600;
    font-size: 0.95rem;
    text-transform: capitalize;
    border-right: 1px solid #0f3460;
    align-self: stretch;
    display: flex;
    align-items: center;
  }
  .row .pages {
    display: flex;
    gap: 10px;
    padding: 10px;
    overflow-x: auto;
    flex: 1;
  }
  .row .pages img {
    height: 450px;
    border-radius: 4px;
    box-shadow: 0 1px 4px rgba(0,0,0,0.4);
    flex-shrink: 0;
    background: white;
  }
  .row .error {
    background: #3d0000;
    color: #ff6b6b;
    padding: 18px 14px;
    font-family: monospace;
    font-size: 0.8rem;
    white-space: pre-wrap;
    flex: 1;
  }
  .row .pages::-webkit-scrollbar { height: 6px; }
  .row .pages::-webkit-scrollbar-track { background: #0f3460; border-radius: 3px; }
  .row .pages::-webkit-scrollbar-thumb { background: #555; border-radius: 3px; }
</style>
</head>
<body>
<h1>Benou Layout Preview</h1>
<div class="meta">$TIMESTAMP — $ok_count/${#examples[@]} compiled</div>
HEADER

    for name in $(printf '%s\n' "${!results[@]}" | sort); do
        label="${name//-/ }"
        echo "<div class=\"row\">"
        echo "  <div class=\"label\">$label</div>"
        if [[ "${results[$name]}" == "ok" ]]; then
            echo "  <div class=\"pages\">"
            for svg in $(find "$TMPDIR/$name" -name '*.svg' -print0 | xargs -0 -r ls -v); do
                printf '    <img src="data:image/svg+xml;base64,'
                base64 -w0 "$svg"
                printf '" alt="%s page">\n' "$label"
            done
            echo "  </div>"
        else
            printf '  <div class="error">%s</div>\n' "$(html_escape "${results[$name]}")"
        fi
        echo "</div>"
    done

    cat <<'FOOTER'
</body>
</html>
FOOTER
} > "$HTML_OUT"

echo "Opening preview..."
if command -v wslpath &>/dev/null; then
    explorer.exe "$(wslpath -w "$HTML_OUT")" || true
elif command -v xdg-open &>/dev/null; then
    xdg-open "$HTML_OUT" || true
else
    echo "Open manually: $HTML_OUT"
fi
echo "Preview written to: $HTML_OUT"

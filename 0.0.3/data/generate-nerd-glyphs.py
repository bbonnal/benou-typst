#!/usr/bin/env python3
"""Regenerate nerd-glyphs.json from the vendored Nerd Font.

Run this after bumping the font in fonts/:

    python3 0.0.2/data/generate-nerd-glyphs.py

The map is what lets components/icons.typ take a name off
https://www.nerdfonts.com/cheat-sheet instead of a codepoint. Keys are the
font's own glyph names (md-alert_outline), which are the cheat-sheet names
minus their "nf-" prefix; icon() accepts either spelling.

Each value is [codepoint, ink-width], the width in thousandths of an em and
measured from the outline, not the advance: Nerd Font packs its icons into
one 0.6 em cell but draws them up to 1.2 em wide and lets the ink hang over.
icon() boxes each glyph to this width so it cannot overprint the next word.

Requires fontTools (pip install fonttools). Nothing at compile time reads
this script — only the JSON it writes — so it is not a package dependency.
"""
import json
import pathlib
import sys

from fontTools.pens.boundsPen import BoundsPen
from fontTools.ttLib import TTFont

HERE = pathlib.Path(__file__).resolve().parent
FONT = HERE.parents[1] / "fonts" / "JetBrainsMonoNerdFont-Regular.ttf"
OUT = HERE / "nerd-glyphs.json"

# Private-use areas only: the BMP block Nerd Fonts uses for Powerline, Font
# Awesome, Devicons, Codicons, Octicons, Seti and the weather set, plus the
# plane-15 block holding the ~6900 Material Design icons. Anything outside
# these is a real character the text font already covers, not an icon.
PUA = ((0xE000, 0xF8FF), (0xF0000, 0xFFFFD))


def main() -> int:
    if not FONT.exists():
        print(f"font not found: {FONT}", file=sys.stderr)
        return 1

    font = TTFont(FONT)
    cmap = font.getBestCmap()
    upm = font["head"].unitsPerEm
    glyphs = font.getGlyphSet()

    out, blank = {}, []
    for cp, name in sorted(cmap.items()):
        if not any(lo <= cp <= hi for lo, hi in PUA):
            continue
        pen = BoundsPen(glyphs)
        glyphs[name].draw(pen)
        if pen.bounds is None:  # no outline to box (a spacer glyph)
            blank.append(name)
            continue
        out[name] = [cp, round(pen.bounds[2] / upm * 1000)]

    OUT.write_text(json.dumps(out, separators=(",", ":"), sort_keys=True))
    size = OUT.stat().st_size / 1024
    print(f"{OUT.name}: {len(out)} glyphs, {size:.0f} KB")
    if blank:
        print(f"  skipped {len(blank)} outline-less glyphs: {', '.join(blank)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

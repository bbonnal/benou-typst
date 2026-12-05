// NEW IN 0.0.3 — landscape pages, for content wider than the text block.
//
// A4 minus 1in margins leaves 451pt. A table with a dozen columns, or a wide
// schematic, does not fit — and shrinking it to fit is how a data table becomes
// unreadable. `landscape[..]` puts that one artifact on its own rotated page and
// hands the document back to portrait afterwards.

#import "../lib.typ": *

#show: report.with(
  title: "Wide Content",
  author: "Benou",
  code: "BENOU",
  uid: "W1DE05",
  date: datetime(year: 2026, month: 9, day: 11),
  heading-numbering: "1.1",
  list-of-tables: true,
)

= The idiom

Put the heading and the prose on the portrait page, and refer to the wide
artifact by label. The reader meets the explanation first and turns the page
once — @tab:channels below.

#landscape[
  #compact-table(
    header: ([Ch], [Name], [Min], [Max], [Mean], [σ], [Units], [Limit], [Margin], [Verdict]),
    caption: [Every acquisition channel on one page — ten columns, no shrinking.],
    [1], [Core], [20.1], [84.3], [52.7], [18.9], [°C], [85], [0.7], scell([Pass], "good"),
    [2], [Surface], [19.8], [59.1], [39.4], [12.2], [°C], [60], [0.9], scell([Pass], "good"),
    [3], [Inlet], [18.2], [24.6], [21.1], [1.8], [°C], [30], [5.4], scell([Pass], "good"),
    [4], [Outlet], [22.7], [71.9], [46.2], [15.1], [°C], [70], [-1.9], scell([Fail], "bad"),
    [5], [Ambient], [19.1], [22.4], [20.8], [0.9], [°C], [25], [2.6], scell([Pass], "good"),
    [6], [Flow], [1.8], [2.1], [1.95], [0.08], [L/min], [1.5], [0.3], scell([Check], "warn"),
  ) <tab:channels>
]

The page after the block is portrait again — nothing to switch back.

= What carries over

Paper, margins, the running header and the footer all follow the layout: only
the orientation changes, because `landscape` sets `flipped` on a page that
otherwise inherits everything. The page number on the rotated page is the same
counter as everywhere else.

= One thing to know

Put the section heading *before* the call, as above. A level-1 heading placed
*inside* the block fires the report's own page break, which leaves an empty
landscape page in front of the content:

#code-block(
  "// wrong — an empty landscape page appears first\n#landscape[\n  = Measurements\n  #styled-table(..)\n]\n\n// right — heading and prose in portrait, the artifact rotated\n= Measurements\nThe full matrix is in @tab:wide.\n#landscape[\n  #styled-table(.., caption: [..]) <tab:wide>\n]",
  lang: "typst",
)

= A bleed page

`landscape(margin: 1cm)[..]` overrides the margins for that page alone, when
even the rotated ones are too generous for a panorama.

Passing `margin:` also drops the running header and footer, and that is not a
convenience — it is a correctness fix. The header and footer live *in* the
margin: shrink it to 1cm and typst draws them off the edge of the page, clipped
through the middle of the glyphs. Asking for a bleed page is asking for the
chrome to get out of the way, so that is the default. `chrome: true` keeps it,
and is only safe if the margin you pass still leaves room for it — about 2cm.

#landscape(margin: 1cm)[
  #align(center + horizon)[
    #fig(
      rect(width: 24cm, height: 8cm, stroke: 0.5pt),
      caption: [A panorama at `margin: 1cm`: 24cm of drawing on a 29.7cm page.],
    ) <fig:panorama>
  ]
]

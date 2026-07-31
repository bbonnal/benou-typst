// Table helpers under load: prose cells, mixed column counts, page breaks,
// numeric grids, and caller overrides. Compiled by preview-all.sh.

#import "../lib.typ": *

#show: report.with(
  title: "Table Helpers",
  author: "Benou",
  date: datetime.today(),
)

= Prose cells

A short label beside a paragraph. The label column takes its natural width,
the prose column takes the rest and wraps.

#styled-table(
  header: ([Objection], [Answer]),
  [It's only for geeks],
  [Not for a long time. Installing Kubuntu takes twenty minutes and asks fewer
   questions than Windows does. You can go years without opening a terminal,
   and the ones you do open are usually a copy-paste away from an answer.],
  [Nothing runs on it],
  [The things most people use all day — a browser, a mail client, an office
   suite, a photo editor — all run natively. The gaps are narrower every year.],
)

The same table with `align: left`, which governs the header row too:

#styled-table(
  header: ([Objection], [Answer]),
  align: left,
  [It's only for geeks],
  [Not for a long time. Installing Kubuntu takes twenty minutes and asks fewer
   questions than Windows does.],
)

= Mixed columns

One prose column among three short ones. The three narrow columns share the
leftover width evenly and the prose still wraps.

#status-table(
  header: ([Check], [Value], [Limit], [Comment]),
  [Bore diameter], [0.75], [0.80], scell([Within tolerance on every part
    measured, though the last two runs trend towards the upper limit.], "good"),
  [Ripple], [48 mV], [50 mV], scell([Marginal. Re-measure with the load bank
    connected before signing off.], "warn"),
  [Leakage], [3.1 µA], [1.0 µA], scell([Out of specification.], "bad"),
)

= Breaking across pages

Forty rows. The table breaks and the caption follows the last chunk.

#styled-table(
  header: ([Row], [Note]),
  caption: [A table taller than the text area.],
  ..range(1, 41).map(i => ([#i], [Measurement #i recorded during the long run.])).flatten(),
)

= Numeric grid

All cells short — the classic case, with no prose to accommodate.

#compact-table(
  header: ([Part], [L1], [L2], [L3], [L4], [L5]),
  [P1], [0.70], [0.71], [0.69], [0.75], [0.70],
  [P2], [1.20], [1.21], [1.19], [1.22], [1.20],
  [P3], [2.05], [2.04], [2.06], [2.05], [2.07],
)

Kept whole with `breakable: false`, and left-aligned:

#compact-table(
  header: ([Part], [L1], [L2]),
  align: left,
  breakable: false,
  [P1], [0.70], [0.71],
  [P2], [1.20], [1.21],
)

= Caller overrides

An explicit `columns:` still wins over the default.

#styled-table(
  header: ([Narrow], [Wide]),
  columns: (6cm, 1fr),
  [Fixed at 6 cm], [The remainder, whatever the page width happens to be.],
)

= Key/value and wide tables

#kv-table((
  "Instrument": [Mitutoyo CMM],
  "Part": [BN-001 Rev. 2],
  "Conditions": [20 °C, 45 % RH, measured after a two-hour soak in the
    metrology room with the doors closed.],
))

#split-table(
  "Char.",
  ("P1", "P2", "P3", "P4", "P5", "P6", "P7", "P8", "P9", "P10", "P11", "P12"),
  (
    ([0.70], [0.71], [0.69], [0.75], [0.70], [0.70], [0.72], [0.71], [0.70],
     [0.73], [0.69], [0.71]),
    ([1.20], [1.21], [1.19], [1.22], [1.20], [1.21], [1.20], [1.20], [1.18],
     [1.21], [1.20], [1.19]),
  ),
  ("Bore", "Length"),
  status: (
    (none, none, "warn", "bad", none, none, none, none, none, none, none, none),
    (none, none, none, none, none, none, none, none, "warn", none, none, none),
  ),
  caption: [Chunked wide table; each chunk stays whole, the set can break.],
)

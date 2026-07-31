#import "../lib.typ": *
#import "_scratch-tables-old.typ": *

#show: report.with(title: "Cmp", author: "T", date: datetime(year: 2026, month: 1, day: 1), short: true, show-git: false)

= Explicit columns, styled

#styled-table(
  columns: (1fr, auto, auto),
  header: ([Name], [Value], [Unit]),
  caption: [styled explicit cols],
  [Alpha], [1.00], [mm],
  [Beta], [2.00], [mm],
  [Gamma], [3.00], [mm],
  [Delta], [4.00], [mm],
  [Epsilon], [5.00], [mm],
)

= Explicit columns, status

#status-table(
  columns: (1fr, auto, auto),
  header: ([Check], [Value], [Limit]),
  caption: [status explicit cols],
  [Bore], scell([0.75], "good"), [0.80],
  [Ripple], scell([48 mV], "warn"), [50 mV],
  [Leak], scell([3.1], "bad"), [1.0],
  [Extra], [x], [y],
)

= Explicit columns, compact

#compact-table(
  columns: (1fr, auto, auto),
  header: ([Part], [L1], [L2]),
  caption: [compact explicit cols],
  [P1], [0.70], [0.71],
  [P2], [1.20], [1.21],
  [P3], [2.05], [2.04],
  [P4], [3.05], [3.04],
)

= kv

#kv-table((
  "Instrument": [CMM],
  "Part": [BN-001],
), caption: [kv])

= wide

#wide-table(
  first-column-header: [X],
  headers: ([H1], [H2], [H3]),
  rows: (([1], [2], [3]), ([4], [5], [6])),
  row-names: ("r1", "r2"),
  caption: [wide],
)

= No header, explicit columns

#styled-table(
  columns: (1fr, auto),
  [a], [1],
  [b], [2],
  [c], [3],
)

= No caption

#compact-table(
  columns: (auto, auto),
  header: ([K], [V]),
  [k1], [v1],
  [k2], [v2],
)

= Default columns (flip expected)

#styled-table(
  header: ([Name], [Value], [Unit]),
  [Alpha], [1.00], [mm],
  [Beta], [2.00], [mm],
)

#status-table(
  header: ([Check], [Value]),
  [Bore], scell([0.75], "good"),
)

#compact-table(
  header: ([Part], [L1], [L2]),
  [P1], [0.70], [0.71],
)

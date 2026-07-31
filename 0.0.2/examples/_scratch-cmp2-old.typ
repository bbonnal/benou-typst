#import "../lib.typ": *
#import "_scratch-tables-old.typ": *

#show: report.with(title: "Cmp2", author: "T", date: datetime(year: 2026, month: 1, day: 1), short: true, show-git: false)

= Header shorter than columns

#styled-table(
  columns: (1fr, auto, auto),
  header: ([Name], [Value]),
  [Alpha], [1.00], [mm],
  [Beta], [2.00], [mm],
)

= Header longer than columns

#styled-table(
  columns: (auto, auto),
  header: ([A], [B], [C]),
  [1], [2],
  [3], [4],
)

= set table align, status

#[
#set table(align: right)
#status-table(
  columns: (auto, auto),
  header: ([A], [B]),
  [aaa], [b],
  [c], [ddd],
)
]

= Long uncaptioned styled table, striping across pages

#styled-table(
  columns: (auto, 1fr),
  header: ([Row], [Note]),
  ..range(1, 46).map(i => ([#i], [Measurement #i recorded during the long run.])).flatten(),
)

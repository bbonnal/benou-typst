#import "../lib.typ": *

#show: report.with(title: "Ref contract", author: "T", date: datetime.today(), toc: true)

= Refs

See @tab:styled, @tab:styled-nb, @tab:styled-align, @tab:kv, @tab:kv-nb,
@tab:status, @tab:status-nb, @tab:wide, @tab:wide-nb, @tab:split,
@tab:compact, @tab:compact-nb, @fig:img.

#styled-table(
  header: ([A], [B]),
  caption: [styled default],
  [a], [b],
) <tab:styled>

#styled-table(
  header: ([A], [B]),
  caption: [styled breakable false],
  breakable: false,
  [a], [b],
) <tab:styled-nb>

#styled-table(
  header: ([A], [B]),
  align: left,
  caption: [styled align left],
  [a], [b],
) <tab:styled-align>

#kv-table(
  (a: [1], b: [2]),
  caption: [kv default],
) <tab:kv>

#kv-table(
  (a: [1], b: [2]),
  caption: [kv breakable false],
  breakable: false,
) <tab:kv-nb>

#status-table(
  header: ([A], [B]),
  caption: [status default],
  [a], scell([b], "good"),
) <tab:status>

#status-table(
  header: ([A], [B]),
  align: right,
  breakable: false,
  caption: [status breakable false + align],
  [a], scell([b], "bad"),
) <tab:status-nb>

#wide-table(
  first-column-header: [X],
  headers: ([H1], [H2]),
  rows: (([1], [2]),),
  row-names: ("r1",),
  caption: [wide default],
) <tab:wide>

#wide-table(
  first-column-header: [X],
  headers: ([H1], [H2]),
  rows: (([1], [2]),),
  row-names: ("r1",),
  breakable: false,
  caption: [wide breakable false],
) <tab:wide-nb>

#split-table(
  "X",
  ("H1", "H2"),
  (([1], [2]),),
  ("r1",),
  breakable: false,
  caption: [split breakable false],
) <tab:split>

#compact-table(
  header: ([A], [B]),
  caption: [compact default],
  [a], [b],
) <tab:compact>

#compact-table(
  header: ([A], [B]),
  align: left,
  breakable: false,
  caption: [compact breakable false + align],
  [a], [b],
) <tab:compact-nb>

#fig(rect(width: 2cm, height: 1cm), caption: [an image-kind figure]) <fig:img>

#fig-grid(
  [#subfig(rect(width: 2cm, height: 1cm), caption: [left]) <fig:pair-a>],
  subfig(rect(width: 2cm, height: 1cm), caption: [right]),
  caption: [a pair],
) <fig:pair>

Subfig ref: @fig:pair-a and parent @fig:pair.

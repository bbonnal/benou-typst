#import "../lib.typ": report

#show: report.with(title: "old default", short: true)

= Old default (1fr, auto)

#table(
  columns: (1fr, auto),
  stroke: 0.5pt,
  inset: 8pt,
  [It's only for geeks],
  [Not for a long time. Installing Kubuntu takes twenty minutes and asks fewer
   questions than Windows does. You can go years without opening a terminal,
   and the ones you do open are usually a copy-paste away from an answer.],
)

= New default (auto, 1fr)

#table(
  columns: (auto, 1fr),
  stroke: 0.5pt,
  inset: 8pt,
  [It's only for geeks],
  [Not for a long time. Installing Kubuntu takes twenty minutes and asks fewer
   questions than Windows does. You can go years without opening a terminal,
   and the ones you do open are usually a copy-paste away from an answer.],
)

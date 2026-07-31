#import "../lib.typ": *

#show: report.with(title: "old default vs new", author: "T", date: datetime.today())

= OLD default (1fr, auto): prose in col 0, short col 1
#styled-table(
  header: ([Description], [Value]),
  columns: (1fr, auto),
  [Not for a long time. Installing Kubuntu takes twenty minutes and asks fewer
   questions than Windows does. You can go years without opening a terminal,
   and the ones you do open are usually a copy-paste away from an answer.],
  [0.75],
  [The things most people use all day — a browser, a mail client, an office
   suite, a photo editor — all run natively.],
  [12],
)

= OLD default (1fr, auto): both prose
#styled-table(
  header: ([Left], [Right]),
  columns: (1fr, auto),
  [Not for a long time. Installing Kubuntu takes twenty minutes and asks fewer
   questions than Windows does. You can go years without opening a terminal.],
  [The things most people use all day — a browser, a mail client, an office
   suite, a photo editor — all run natively. The gaps narrow every year.],
)

= all-1fr for comparison
#styled-table(
  header: ([Left], [Right]),
  columns: (1fr, 1fr),
  [Not for a long time. Installing Kubuntu takes twenty minutes and asks fewer
   questions than Windows does. You can go years without opening a terminal.],
  [The things most people use all day — a browser, a mail client, an office
   suite, a photo editor — all run natively. The gaps narrow every year.],
)

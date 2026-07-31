#import "../lib.typ": *

#show: report.with(title: "prose in first column", author: "T", date: datetime.today())

= prose in col 0, short col 1 (default columns now auto,1fr)
#styled-table(
  header: ([Description], [Value]),
  [Not for a long time. Installing Kubuntu takes twenty minutes and asks fewer
   questions than Windows does. You can go years without opening a terminal,
   and the ones you do open are usually a copy-paste away from an answer.],
  [0.75],
  [The things most people use all day — a browser, a mail client, an office
   suite, a photo editor — all run natively.],
  [12],
)

= prose in BOTH columns
#styled-table(
  header: ([Left], [Right]),
  [Not for a long time. Installing Kubuntu takes twenty minutes and asks fewer
   questions than Windows does. You can go years without opening a terminal.],
  [The things most people use all day — a browser, a mail client, an office
   suite, a photo editor — all run natively. The gaps narrow every year.],
)

= single-column table (header of 1)
#styled-table(
  header: ([Only],),
  [alpha], [beta],
)

= compact numeric grid, 6 cols
#compact-table(
  header: ([Part], [L1], [L2], [L3], [L4], [L5]),
  [P1], [0.70], [0.71], [0.69], [0.75], [0.70],
)

= long first column label, no prose elsewhere
#status-table(
  header: ([A very long characteristic name indeed for column zero], [V], [L]),
  [Bore diameter measured at the flange face], [0.75], [0.80],
)

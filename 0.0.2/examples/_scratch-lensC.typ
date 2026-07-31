#import "../lib.typ": *

#show: report.with(title: "breakable", author: "T", date: datetime.today())

= brk false no caption
#v(15cm)
#styled-table(
  header: ([Row], [Note]),
  breakable: false,
  ..range(1, 16).map(i => ([#i], [Measurement #i])).flatten(),
)

= brk false WITH caption
#v(15cm)
#styled-table(
  header: ([Row], [Note]),
  caption: [pinned whole],
  breakable: false,
  ..range(1, 16).map(i => ([#i], [Measurement #i])).flatten(),
)

= brk true WITH caption
#v(15cm)
#styled-table(
  header: ([Row], [Note]),
  caption: [should break],
  ..range(1, 16).map(i => ([#i], [Measurement #i])).flatten(),
)

= brk false, taller than a page, with caption
#styled-table(
  header: ([Row], [Note]),
  caption: [oversized pinned],
  breakable: false,
  ..range(1, 60).map(i => ([#i], [Measurement #i])).flatten(),
)

= kv-table breakable false
#v(15cm)
#kv-table(
  breakable: false,
  ..(:),
  data: range(1, 16).map(i => ("Key " + str(i), [Value #i])),
)

= compact breakable false
#v(15cm)
#compact-table(
  header: ([A], [B]),
  breakable: false,
  ..range(1, 26).map(i => ([#i], [v#i])).flatten(),
)

= status breakable false
#v(15cm)
#status-table(
  header: ([A], [B]),
  breakable: false,
  ..range(1, 16).map(i => ([#i], [v#i])).flatten(),
)

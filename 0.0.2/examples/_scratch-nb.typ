#import "../lib.typ": *
#show: report.with(title: "nb", author: "T", date: datetime.today(), short: true)
#block(height: 150mm, width: 100%, fill: luma(240))[filler]
#styled-table(
  header: ([A], [B]),
  caption: [CAPTION-MUST-STAY-WITH-BODY],
  breakable: false,
  [a], [b],
) <tab:nb>
Ref: @tab:nb

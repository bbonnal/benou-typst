#import "../lib.typ": *

#show: report.with(title: "align forms", author: "T", date: datetime.today())

= single alignment
#styled-table(header: ([A],[B],[C]), align: right, [1],[2],[3])

= 2D alignment
#styled-table(header: ([A],[B],[C]), align: left + horizon, [1],[2],[3])

= array full length
#styled-table(header: ([A],[B],[C]), align: (left, center, right), [1],[2],[3])

= array SHORT (2 for 3 cols)
#styled-table(header: ([A],[B],[C]), align: (left, right), [1],[2],[3])

= array LONGER than cols
#styled-table(header: ([A],[B]), align: (left, right, center, left), [1],[2])

= function (col, row)
#styled-table(header: ([A],[B],[C]), align: (col, row) => if row == 0 { center } else if col == 0 { left } else { right }, [1],[2],[3])

= status-table with array
#status-table(header: ([A],[B]), align: (right, left), [x],[y])

= compact-table with function
#compact-table(header: ([A],[B]), align: (c, r) => if c == 0 { left } else { right }, [x],[y])

= alignment on table with no header
#styled-table(columns: 3, align: right, [1],[2],[3])

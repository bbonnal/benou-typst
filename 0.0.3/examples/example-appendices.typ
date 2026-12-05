// NEW IN 0.0.3 — appendices, and the element lists that go with them.
//
// A long report needs two things 0.0.2 could not do: lettered appendices whose
// figures and tables renumber per appendix, and front-matter lists of the
// figures, tables and listings it contains.

#import "../lib.typ": *

#show: report.with(
  title: "Thermal Qualification of the BN-400 Housing",
  author: "Benou",
  code: "BENOU",
  uid: "A7K2QN",
  date: datetime(year: 2026, month: 9, day: 11),
  heading-numbering: "1.1",
  toc: true,
  // The three element lists. Each is independent — switch on only the ones the
  // document actually has.
  list-of-figures: true,
  list-of-tables: true,
  list-of-listings: true,
)

= Method

Body sections number normally, and so do the figures and tables inside them:
@fig:rig is Figure 1, @tab:limits is Table 1. Note that they are counted
separately — each kind has its own sequence.

#fig(rect(width: 5cm, height: 2.5cm), caption: [The instrumented test rig.]) <fig:rig>

#styled-table(
  header: ([Channel], [Limit], [Unit]),
  caption: [Acceptance limits.],
  [Core], [85], [°C],
  [Surface], [60], [°C],
) <tab:limits>

= Results

All channels stayed inside the limits of @tab:limits.

#code-block(
  "peak = frame.max(axis=0)\nassert (peak < limits).all()",
  lang: "python",
  caption: [Acceptance check.],
) <lst:check>

// ---------------------------------------------------------------------------
// Everything after this line is an appendix. One show rule, once.
// ---------------------------------------------------------------------------
#show: appendix

= Test Bench

Sections now letter from A, and the heading reads "Appendix A" — the word comes
from the document's `lang:`, so a French report says "Annexe A". Pass
`label:` to override it, or `label: none` for a bare "A".

Figures restart *inside each appendix* and carry its letter, which is the whole
point: an appendix can be added, moved or dropped without renumbering anything
in the body. @fig:bench is Figure A.1 and @fig:wiring is A.2.

#fig(rect(width: 4cm, height: 2cm), caption: [Bench layout.]) <fig:bench>

#fig(rect(width: 4cm, height: 2cm), caption: [Sensor wiring.]) <fig:wiring>

Equations are lettered too:

$ T_"core" = T_"amb" + P dot R_"th" $ <eq:thermal>

= Raw Data

A second appendix restarts the count: @fig:trace is Figure B.1, not A.3. Tables
keep their own sequence, so @tab:raw is Table B.1 even though a figure with the
same number sits above it.

#fig(rect(width: 4cm, height: 2cm), caption: [Full temperature trace.]) <fig:trace>

#styled-table(
  header: ([t (s)], [Core], [Surface]),
  caption: [First rows of the raw log.],
  [0], [21.4], [21.3],
  [10], [38.9], [29.7],
  [20], [61.2], [44.1],
) <tab:raw>

Every reference above is a real counter, not a hand-written label, so the lists
in the front matter pick the appendix items up already lettered — look for
"Figure A.1" and "Table B.1" there.

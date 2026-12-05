// NEW IN 0.0.3 — sign-off blocks and draft markers.
//
// Two things a document in progress needs: a record of who approved it, and a
// way to mark what is still missing that cannot be forgotten about.

#import "../lib.typ": *

#show: report.with(
  title: "Coolant Loop Revision B",
  doc-type: "Engineering Policy",
  author: "Benou",
  code: "BENOU",
  uid: "S1GN0F",
  date: datetime(year: 2026, month: 9, day: 11),
  draft: true,
  heading-numbering: "1.1",

  // Sign-off rows, rendered as an "Approval" page in the front matter. Leave
  // `date` out and the column is blank, to be filled in by hand after printing.
  approval: (
    (role: "Prepared by", name: "B. Bonnal", date: "2026-09-04"),
    (role: "Reviewed by", name: "M. Dupont", date: "2026-09-09"),
    (role: "Approved by", name: "A. Meier"),
  ),

  // Collect every #todo[..] into an "Open Points" page, with page numbers.
  // Worth switching on for exactly as long as the document is a draft.
  todo-summary: true,
)

= Scope

This policy covers the coolant loop on every BN-400 variant.

#todo[Confirm whether the -HT variant is in scope; ask the product owner.]

= Limits

The loop is qualified to 2.1 L/min continuous.

#todo(kind: "CHECK")[
  Is 2.1 L/min still the qualified figure after the pump change? The 2025
  report says 1.8.
]

Markers are deliberately *always* visible — they are not hidden outside draft
builds. A marker that disappears when `draft:` goes false is a marker that
ships; the point of writing one is that the document keeps looking unfinished
until somebody deals with it. The "Open Points" page in the front matter is how
you find them all without rereading, and `benou release` is the gate that stops
a draft going out by accident.

= Approval

The block on the front-matter page is the `signatures` component, and it can be
placed inline anywhere too — here with a caption, which makes it a numbered
table like any other:

#signatures(
  (role: "Author", name: "B. Bonnal", date: "2026-09-04"),
  (role: "QA", name: "S. Roth"),
  caption: [Sign-off for revision B.],
) <tab:signoff>

Column headings follow the document's `lang:`, so the same call prints
Fonction/Nom/Date/Signature in a French document and
Funktion/Name/Datum/Unterschrift in a German one. `height:` sets how much room
there is to sign in; the default 1.4cm suits a printed page.

Referenced like anything else: @tab:signoff.

= Nothing left open

When every marker has been dealt with, the summary page says so rather than
printing an empty block — so an "Open Points" page that reads "No open points."
is a positive statement, not a leftover.

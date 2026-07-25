// Build: benou compile <this-file>   (injects git provenance; date + stamp)
#import "@local/benou:{{VERSION}}": report, styled-table, fig, code-block, note

#show: report.with(
  title: "Document Title",
  doc-type: "Technical Report",
  author: "{{AUTHOR}}",
  code: "{{CODE}}",     // ID prefix (default BENOU; set with `benou new -c CODE`)
  uid: "{{UID}}",       // unique ID, generated once by `benou new` (never edit)
  // date: auto — prints this file's last-commit date when built with benou
  draft: true,
  toc: true,
)

= Introduction

Start writing here.

// Inputs live in assets/: figures/ for anything embedded, data/ for
// anything parsed, bib/ for anything cited (paper PDF filed by citekey).
//   #fig(image("assets/figures/chart.svg"), caption: [Chart])
//   #let rows = csv("assets/data/results.csv")
//   #styled-table(header: rows.first(), ..rows.slice(1).flatten())
//   @knuth1984 → assets/bib/papers/knuth1984.pdf

#note[Authoring reference for every component: `benou cheatsheet`.]

// #bibliography("assets/bib/refs.yml")

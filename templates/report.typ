// Build: benou compile <this-file>   (injects git provenance; date + stamp)
#import "@local/benou:{{VERSION}}": *

#show: report.with(
  id: toml(".benou-id"),  // frozen identity: type, code, year, uid — `benou retype` changes the type
  title: "Document Title",
  author: "{{AUTHOR}}",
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

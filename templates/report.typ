// Build: benou compile <this-file>   (injects git provenance; date + stamp)
#import "@local/benou:{{VERSION}}": report, styled-table, fig, code-block, note

#show: report.with(
  title: "Document Title",
  doc-type: "Technical Report",
  author: "{{AUTHOR}}",
  code: "BENOU",
  sequence: 1,
  // date: auto — prints this file's last-commit date when built with benou
  draft: true,
  toc: true,
)

= Introduction

Start writing here.

#note[Authoring reference for every component: `benou cheatsheet`.]

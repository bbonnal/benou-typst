// Build: benou compile <this-file>   (injects git provenance)
#import "@local/benou:{{VERSION}}": *

#show: slides.with(
  id: toml(".benou-id"),  // frozen identity: type, code, year, uid
  title: "Presentation Title",
  subtitle: "Subtitle",
  author: "{{AUTHOR}}",
  event: none,
  aspect-ratio: "16-9",
  notes: false,
)

= Section Title

== First Slide

- First point
- Second point

#speaker-note[Only visible with `notes: true`.]

== Two Columns

#two-col-slide(title: "Comparison",
  [Left column],
  [Right column],
)

// Inputs live in assets/: figures/ for anything embedded, data/ for
// anything parsed, bib/refs.yml (+ bib/papers/<citekey>.pdf) for citations.
// #bibliography("assets/bib/refs.yml")

// Build: benou compile <this-file>   (injects git provenance)
#import "@local/benou:{{VERSION}}": slides, two-col-slide, highlight-box, speaker-note

#show: slides.with(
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

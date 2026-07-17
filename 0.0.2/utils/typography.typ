// Font stacks. Both primaries are vendored in the package repo's fonts/
// dir (the benou CLI passes --font-path), so they resolve on any machine.
// DejaVu Sans Mono is embedded in typst itself — safe even hermetic.

#let font-sans = ("Source Sans 3",)
#let font-mono = ("JetBrainsMono NF", "DejaVu Sans Mono")

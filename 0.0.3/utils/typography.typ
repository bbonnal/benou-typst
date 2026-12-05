// Font stacks. Both primaries are vendored in the package repo's fonts/
// dir (the benou CLI passes --font-path), so they resolve on any machine.
// DejaVu Sans Mono is embedded in typst itself — safe even hermetic.

#let font-sans = ("Source Sans 3",)
#let font-mono = ("JetBrainsMono NF", "DejaVu Sans Mono")

// Icon glyphs live in the private-use area of the same Nerd Font that serves
// as the mono face, so they cost no extra dependency and no extra file. The
// vendored copy answers to "JetBrainsMono NF" — the abbreviated family name
// is the one typst reads, and it is the only name listed on purpose: typst
// warns about every family in a stack it cannot find, even when an earlier
// one already matched, and `benou release` refuses a build that warns
// (--allow-warnings overrides). A fallback here would fire that warning on
// every hermetic build, so every release would need the override.
#let font-icons = ("JetBrainsMono NF",)

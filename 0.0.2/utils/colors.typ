// Color system: benou palette, accent derivation, status and plot colors

// Benou brand palette (Inkscape/GIMP source of truth)
#let palette = (
  black:      rgb("#000000"),
  blue:       rgb("#0658CF"),
  green:      rgb("#28B464"),
  dark-gray:  rgb("#333333"),
  warm-gray:  rgb("#706C61"),
  purple:     rgb("#B446A7"),
  red:        rgb("#CE2A07"),
  light-gray: rgb("#D6D5D0"),
  yellow:     rgb("#E7E65A"),
  white:      rgb("#FFFFFF"),
)

// Softer variants (terminal palette)
#let palette-soft = (
  salmon: rgb("#f57f6c"),
  green:  rgb("#52b87a"),
  amber:  rgb("#d99530"),
  sky:    rgb("#7fb6ed"),
  pink:   rgb("#f88aaf"),
  cyan:   rgb("#32c5d2"),
)

// Color cycle for plots, charts, and data series
#let plot-colors = (
  rgb("#0658CF"),  // blue
  rgb("#CE2A07"),  // red
  rgb("#28B464"),  // green
  rgb("#B446A7"),  // purple
  rgb("#d99530"),  // amber
  rgb("#32c5d2"),  // cyan
  rgb("#f88aaf"),  // pink
  rgb("#E7E65A"),  // yellow
)

// Accent palette derivation (for components)
#let accent-palette(color) = (
  base: color,
  dark: color.darken(10%),
  light: color.lighten(40%),
  border: color.lighten(40%),
  subtle: color.lighten(60%),
  tint: color.lighten(95%),
)

// Status colors (from benou palette)
#let status-colors = (
  success: rgb("#28B464"),
  warning: rgb("#d99530"),
  error:   rgb("#CE2A07"),
)

#let status-color(status) = {
  if status == 1 or status == "pass" or status == "success" { status-colors.success }
  else if status == 2 or status == "warn" or status == "warning" { status-colors.warning }
  else if status == 3 or status == "fail" or status == "error" { status-colors.error }
  else { none }
}

// Global accent state (default: black for B&W layout chrome)
#let _benou-accent = state("benou-accent", black)
#let get-accent() = _benou-accent.get()
#let set-accent(color) = _benou-accent.update(color)

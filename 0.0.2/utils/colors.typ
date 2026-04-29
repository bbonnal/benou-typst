// Color system: accent palette derivation and status colors

#let accent-palette(color) = (
  base: color,
  dark: color.darken(10%),
  light: color.lighten(40%),
  border: color.lighten(40%),
  subtle: color.lighten(60%),
  tint: color.lighten(95%),
)

#let status-colors = (
  success: rgb("#6FCF97"),
  warning: rgb("#F2994A"),
  error: rgb("#EB5757"),
)

#let status-color(status) = {
  if status == 1 or status == "pass" or status == "success" { status-colors.success }
  else if status == 2 or status == "warn" or status == "warning" { status-colors.warning }
  else if status == 3 or status == "fail" or status == "error" { status-colors.error }
  else { none }
}

#let _benou-accent = state("benou-accent", rgb("#2C5AA0"))
#let get-accent() = _benou-accent.get()
#let set-accent(color) = _benou-accent.update(color)

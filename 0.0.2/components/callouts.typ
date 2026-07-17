// Callout / admonition boxes (colors from benou palette)

#import "../utils/colors.typ": palette, palette-soft

#let _callout-defaults = (
  note:      (color: palette.blue, icon: [ℹ]),
  warning:   (color: palette-soft.amber, icon: [⚠]),
  tip:       (color: palette.green, icon: [✓]),
  important: (color: palette.purple, icon: [!]),
  caution:   (color: palette.red, icon: [✕]),
  alert:     (color: palette.red, icon: [⚠]),
)

#let callout(
  body,
  kind: "note",
  title: auto,
  icon: auto,
  accent: auto,
  width: 100%,
  inset: 12pt,
  radius: 3pt,
) = {
  let defaults = _callout-defaults.at(kind, default: _callout-defaults.note)
  let color = if accent == auto { defaults.color } else { accent }
  let the-icon = if icon == auto { defaults.icon } else if icon == none { [] } else { icon }
  let the-title = if title == auto {
    let first = upper(kind.first())
    let rest = kind.slice(1)
    first + rest
  } else { title }

  block(
    width: width,
    stroke: (left: 3pt + color),
    fill: color.lighten(95%),
    radius: radius,
    inset: inset,
    {
      text(weight: "bold", fill: color)[#the-icon #the-title]
      v(0.4em)
      body
    },
  )
}

#let note(body, title: auto) = callout(body, kind: "note", title: title)
#let warning(body, title: auto) = callout(body, kind: "warning", title: title)
#let tip(body, title: auto) = callout(body, kind: "tip", title: title)
#let important(body, title: auto) = callout(body, kind: "important", title: title)
#let caution(body, title: auto) = callout(body, kind: "caution", title: title)
#let alert(body, title: auto) = callout(body, kind: "alert", title: title)

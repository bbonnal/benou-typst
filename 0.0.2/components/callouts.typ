// Callout / admonition boxes — grayscale by design.
//
// Severity is encoded structurally, not chromatically, so the boxes survive a
// B&W laser printer and stay cheap to print:
//   soft   — light shading + grey side rule                  (note, tip)
//   strong — deeper shading + hairline outline + black rule  (warning, important)
//   severe — shading + outline + inverted title band         (caution, alert)
// Pass `accent: <color>` to opt a single box back into color.

#let _tiers = (
  soft: (
    fill: luma(246), label: luma(70), bar: 2pt + luma(140), outline: none, band: false,
  ),
  strong: (
    fill: luma(238), label: black, bar: 3pt + black, outline: 0.5pt + luma(130), band: false,
  ),
  severe: (
    fill: luma(238), label: white, bar: none, outline: 0.75pt + black, band: true,
  ),
)

#let _callout-defaults = (
  note:      (tier: "soft",   icon: [ℹ]),
  tip:       (tier: "soft",   icon: [✓]),
  warning:   (tier: "strong", icon: [⚠]),
  important: (tier: "strong", icon: [!]),
  caution:   (tier: "severe", icon: [✕]),
  alert:     (tier: "severe", icon: [⚠]),
)

#let callout(
  body,
  kind: "note",
  title: auto,
  icon: auto,
  accent: auto,
  tier: auto,
  width: 100%,
  inset: 12pt,
  radius: 3pt,
) = {
  let defaults = _callout-defaults.at(kind, default: _callout-defaults.note)
  let t = _tiers.at(if tier == auto { defaults.tier } else { tier })

  // Grayscale by default; an explicit accent tints the same structure.
  let coloured = accent != auto
  let fill = if coloured { accent.lighten(95%) } else { t.fill }
  let bar = if coloured and t.bar != none { t.bar.thickness + accent } else { t.bar }
  let outline = if coloured and t.outline != none { t.outline.thickness + accent.lighten(45%) } else { t.outline }
  let band-fill = if coloured { accent } else { black }
  let label-ink = if coloured and not t.band { accent } else { t.label }

  let the-icon = if icon == auto { defaults.icon } else { icon }
  let the-title = if title == auto { upper(kind) } else { title }
  let label-body = if the-icon != none and the-title != none {
    [#the-icon~ #the-title]
  } else if the-icon != none { the-icon } else { the-title }
  let label = if label-body != none {
    text(weight: "bold", size: 0.85em, tracking: 0.09em, fill: label-ink, label-body)
  }

  if t.band and label != none {
    // Inverted band: the loudest device available without colour. Built from
    // plain nested blocks (no stack/clip) so a long body still breaks pages.
    block(
      width: width,
      stroke: outline,
      radius: radius,
      inset: 0pt,
      {
        set block(spacing: 0pt)
        block(
          width: 100%,
          fill: band-fill,
          inset: (x: inset, y: 0.55 * inset),
          radius: (top: radius),
          label,
        )
        block(width: 100%, fill: fill, inset: inset, radius: (bottom: radius), body)
      },
    )
  } else {
    block(
      width: width,
      fill: fill,
      stroke: if t.band { outline } else if outline == none { (left: bar) } else { (rest: outline, left: bar) },
      radius: radius,
      inset: inset,
      {
        if label != none {
          label
          v(0.4em)
        }
        body
      },
    )
  }
}

#let note(body, title: auto) = callout(body, kind: "note", title: title)
#let warning(body, title: auto) = callout(body, kind: "warning", title: title)
#let tip(body, title: auto) = callout(body, kind: "tip", title: title)
#let important(body, title: auto) = callout(body, kind: "important", title: title)
#let caution(body, title: auto) = callout(body, kind: "caution", title: title)
#let alert(body, title: auto) = callout(body, kind: "alert", title: title)

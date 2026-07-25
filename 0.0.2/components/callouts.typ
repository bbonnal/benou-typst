// Callout / admonition boxes — grayscale by design.
//
// Severity is encoded structurally, not chromatically, so the boxes survive a
// B&W laser printer and stay cheap to print. Five kinds, each with its own
// silhouette — recognisable in a thumbnail, not just by reading the word.
// Three axes escalate independently:
//
//   kind       enclosure         ground     icon
//   note       left rule         unfilled   ○  hollow circle
//   tip        dashed box        unfilled   ✓  check
//   important  none              filled     ●  solid circle
//   warning    box + black rule  unfilled   △  hollow triangle
//   caution    box + title band  filled     ▲  solid triangle
//
// Circles inform, triangles hazard; hollow is quiet, solid is loud. Every icon
// is present in Source Sans 3, so it inherits the label's weight instead of
// silently falling back to a mono font (ℹ and ⚠ are not in the sans and used
// to arrive from JetBrains Mono / DejaVu at the wrong weight).
//
// Pass `accent: <color>` to opt a single box back into color.

#let _dashed(paint) = stroke(paint: paint, thickness: 0.5pt, dash: "dashed")

// Rebuild a stroke in a new paint, preserving thickness and dash pattern.
#let _tint(s, paint) = if s == none { none } else {
  stroke(paint: paint, thickness: s.thickness, dash: s.dash)
}

#let _tiers = (
  aside: (
    fill: none, bar: 2pt + luma(160), outline: none, band: false, label: luma(70),
  ),
  hint: (
    fill: none, bar: none, outline: _dashed(luma(155)), band: false, label: luma(70),
  ),
  mark: (
    fill: luma(242), bar: none, outline: none, band: false, label: black,
  ),
  frame: (
    fill: none, bar: 2.5pt + black, outline: 0.5pt + luma(90), band: false, label: black,
  ),
  stop: (
    fill: luma(240), bar: none, outline: 0.75pt + black, band: true, label: white,
  ),
)

// Back-compat: the pre-0.0.2 three-tier names map onto the nearest new tier,
// by reference so the two sets cannot drift apart.
#let _tiers = _tiers + (
  soft: _tiers.aside,
  strong: _tiers.frame,
  severe: _tiers.stop,
)

// `size` scales the icon against the label. Source Sans draws the geometric
// shapes small on the em — the triangles in particular need pushing to hold
// their own beside bold caps.
#let _callout-defaults = (
  note:      (tier: "aside", icon: [○], size: 1.0),
  tip:       (tier: "hint",  icon: [✓], size: 1.0),
  important: (tier: "mark",  icon: [●], size: 1.0),
  warning:   (tier: "frame", icon: [△], size: 1.75),
  caution:   (tier: "stop",  icon: [▲], size: 1.75),
  // `alert` is retained as an alias of `caution`; it never said anything
  // `warning` and `caution` did not already say.
  alert:     (tier: "stop",  icon: [▲], size: 1.75),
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
  let bar = if coloured { _tint(t.bar, accent) } else { t.bar }
  let outline = if coloured { _tint(t.outline, accent.lighten(45%)) } else { t.outline }
  let band-fill = if coloured { accent } else { black }
  let label-ink = if coloured and not t.band { accent } else { t.label }

  let the-icon = if icon == auto { defaults.icon } else { icon }
  let the-title = if title == auto { upper(kind) } else { title }
  let label-body = if the-icon != none and the-title != none {
    [#text(size: defaults.size * 1em, the-icon)~ #the-title]
  } else if the-icon != none { the-icon } else { the-title }
  let label = if label-body != none {
    text(weight: "bold", size: 0.85em, tracking: 0.09em, fill: label-ink, label-body)
  }

  // Only the sides a tier actually asks for; a tier may want neither.
  let sides = (:)
  if outline != none { sides.insert("rest", outline) }
  if bar != none { sides.insert("left", bar) }
  let box-stroke = if sides.len() == 0 { none } else { sides }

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
      stroke: box-stroke,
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
// Deprecated alias of `caution`, kept so existing documents keep compiling.
#let alert(body, title: auto) = callout(body, kind: "alert", title: title)

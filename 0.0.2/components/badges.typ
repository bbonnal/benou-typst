// Inline badges and pills

#import "../utils/colors.typ": accent-palette, get-accent

#let badge(body, color: auto, size: 0.85em, radius: 3pt) = context {
  let c = if color == auto { get-accent() } else { color }
  let pal = accent-palette(c)
  box(
    fill: pal.base,
    inset: (x: 6pt, y: 2pt),
    radius: radius,
    text(size: size, fill: white, weight: "medium", body),
  )
}

#let pill(body, color: auto, size: 0.85em, radius: 3pt) = context {
  let c = if color == auto { get-accent() } else { color }
  let pal = accent-palette(c)
  box(
    fill: pal.tint,
    stroke: 1pt + pal.border,
    inset: (x: 6pt, y: 2pt),
    radius: radius,
    text(size: size, fill: pal.dark, body),
  )
}

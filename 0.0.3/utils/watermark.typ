// Draft / confidential watermark overlay, across the page diagonal.
//
// Drawn as SVG on purpose: Typst embeds SVG text as outlines, whereas plain
// text rotated by a non-right angle is mis-rendered by MuPDF 1.28 (zathura) —
// glyphs blown up and stacked in the bottom-right corner.

#let draft-watermark(label) = {
  // A4 in pt; the angle follows its diagonal. Long labels shrink to fit.
  let (w, h) = (595.28, 841.89)
  let angle = calc.atan2(w, h).deg()
  let size = calc.min(200, 1500 / label.len())
  let svg = (
    "<svg xmlns='http://www.w3.org/2000/svg' width='" + str(w) + "' height='" + str(h) + "'>"
    + "<text x='" + str(w / 2) + "' y='" + str(h / 2) + "'"
    + " transform='rotate(-" + str(angle) + " " + str(w / 2) + " " + str(h / 2) + ")'"
    + " text-anchor='middle' dominant-baseline='central'"
    + " font-family='Source Sans 3' font-weight='bold' font-size='" + str(size) + "'"
    + " fill='black' fill-opacity='0.03'>" + label + "</text></svg>"
  )
  image(bytes(svg), width: 100%, height: 100%)
}

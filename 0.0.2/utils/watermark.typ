// Draft / confidential watermark overlay

#let draft-watermark(label) = {
  place(center + horizon,
    text(size: 72pt, fill: rgb(0, 0, 0, 10), weight: "bold",
      rotate(45deg, label)))
}

// Business letter layout — clean B&W, Swiss SN 010130 envelope window positioning

#import "../utils/typography.typ": font-sans

#let default-logo = read("../assets/logo.pdf", encoding: none)

#let letter(
  // Sender info (displayed in letterhead)
  sender-name: "Benou",
  sender-address: none,
  sender-phone: none,
  sender-email: none,

  // Recipient
  recipient-name: none,
  recipient-address: none,

  // Letter metadata
  date: datetime.today(),
  subject: none,
  reference: none,
  salutation: none,
  closing: none,
  signature-image: none,
  signer-name: none,
  signer-title: none,
  enclosures: (),
  cc: (),
  logo: default-logo,
  lang: "en",

  body,
) = {
  // SN 010130 / DIN 5008 dimensions:
  // Address window on C5/6 envelope: left edge 20mm, top edge ~48mm, width 100mm, height 35mm
  // We position the address block so it falls inside the window after folding.
  // Top margin is 20mm (for letterhead area above), address block starts at ~45mm from page top.

  set page(
    paper: "a4",
    margin: (left: 25mm, right: 20mm, top: 20mm, bottom: 25mm),
    header: none,
    footer: none,
  )

  set text(font: font-sans, size: 11pt, lang: lang)
  set par(justify: false, leading: 0.65em)

  // === Letterhead (top of page 1) ===
  grid(
    columns: (1fr, auto),
    align: (left + bottom, right + bottom),
    { if logo != none { image(logo, height: 2em) } },
    {
      set text(size: 8pt, fill: luma(80))
      if sender-name != none { text(weight: "bold", sender-name); linebreak() }
      if sender-address != none { sender-address; linebreak() }
      if sender-phone != none { [Tel: #sender-phone]; linebreak() }
      if sender-email != none { sender-email }
    },
  )
  v(0.3em)
  line(length: 100%, stroke: 0.5pt)

  // === Fold marks (for C5/6 envelope) ===
  // First fold at 105mm from top, second at 210mm
  place(top + left, dx: -25mm + 3mm, dy: 105mm - 20mm,
    line(length: 6mm, stroke: 0.25pt + luma(180)))
  place(top + left, dx: -25mm + 3mm, dy: 210mm - 20mm,
    line(length: 6mm, stroke: 0.25pt + luma(180)))

  // === Recipient address block ===
  // Positioned at 45mm from page top = 25mm below our 20mm top margin
  // This places it squarely in the envelope window zone (48-83mm from top)
  v(25mm)

  // Recipient block — the only thing in the window zone
  block(width: 90mm, height: 30mm, {
    if recipient-name != none { recipient-name; linebreak() }
    if recipient-address != none { recipient-address }
  })

  v(10mm)

  // === Date and reference (right-aligned) ===
  {
    set align(right)
    if lang == "de" {
      text(date.display("[day]. [month repr:long] [year]"))
    } else if lang == "fr" {
      text(date.display("[day] [month repr:long] [year]"))
    } else {
      text(date.display("[month repr:long] [day], [year]"))
    }
    if reference != none {
      linebreak()
      text(size: 9pt, fill: luma(100))[Ref: #reference]
    }
  }

  v(1em)

  // === Subject ===
  if subject != none {
    text(weight: "bold", size: 12pt, subject)
    v(1em)
  }

  // === Salutation ===
  if salutation != none {
    salutation
    v(0.8em)
  }

  // === Body ===
  body

  // === Closing ===
  if closing != none {
    v(1em)
    closing
  }

  v(if signature-image != none { 0.5em } else { 3em })

  if signature-image != none {
    image(signature-image, height: 2.5em)
    v(0.3em)
  }

  if signer-name != none {
    text(weight: "bold", signer-name)
    if signer-title != none {
      linebreak()
      text(size: 10pt, fill: luma(80), signer-title)
    }
  }

  // === Enclosures ===
  if enclosures.len() > 0 {
    v(2em)
    text(weight: "bold", size: 10pt)[
      #if lang == "de" [Beilage(n):]
      else if lang == "fr" [Annexe(s) :]
      else [Enclosure(s):]
    ]
    for enc in enclosures {
      linebreak()
      [- #enc]
    }
  }

  // === CC ===
  if cc.len() > 0 {
    v(1em)
    text(weight: "bold", size: 10pt)[
      #if lang == "de" [Kopie an:]
      else if lang == "fr" [Copie à :]
      else [CC:]
    ]
    for recipient in cc {
      linebreak()
      [- #recipient]
    }
  }
}

// Business letter layout — clean B&W, Swiss SN 010130 envelope window positioning

#import "../utils/typography.typ": font-sans
#import "../utils/letterhead.typ": letterhead
#import "../utils/versioning.typ": git-stamp, has-git, resolve-date, provenance-keywords
#import "../utils/docid.typ": format-doc-id, resolve-identity

#let default-logo = read("../assets/logo.pdf", encoding: none)

// datetime.display() always prints English month names, so fr/de spell them out
#let _month-names = (
  fr: ("janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"),
  de: ("Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"),
)

#let letter(
  // Sender info (displayed in letterhead)
  sender-name: "Benou",
  sender-address: none,
  sender-phone: none,
  sender-email: none,
  sender-url: none,

  // Recipient
  recipient-name: none,
  recipient-address: none,

  // Letter metadata
  date: auto,                        // auto → git commit date (via benou) or today
  city: none,                        // place before the date: "Renens, le 17 juillet 2026"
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
  show-git: auto,

  // Document ID — frozen at creation in .benou-id, handed over whole with
  // `id: toml(".benou-id")`. The fields below still work for sources written
  // before that, but must not contradict a frozen value.
  id: none,
  code: none,
  uid: none,
  year: none,
  revision: none,

  body,
) = {
  let date = resolve-date(date)
  let show-git-stamp = if show-git == auto { has-git } else { show-git }
  let ident = resolve-identity(id, code: code, uid: uid, year: year, default-type: "Letter")
  let the-doc-id = format-doc-id(
    code: ident.code, uid: ident.uid, year: ident.year, date: date,
    doc-type: ident.doc-type, abbrev: ident.abbrev, revision: revision,
  )

  set document(
    title: if subject != none { subject } else { "Letter" },
    author: if type(sender-name) == str { (sender-name,) } else { () },
    keywords: provenance-keywords(doc-id: the-doc-id),
  )
  // SN 010130 / DIN 5008 dimensions:
  // Address window on C5/6 envelope: left edge 20mm, top edge ~48mm, width 100mm, height 35mm
  // We position the address block so it falls inside the window after folding.
  // Top margin is 20mm (for letterhead area above), address block starts at ~45mm from page top.

  set page(
    paper: "a4",
    margin: (left: 25mm, right: 20mm, top: 20mm, bottom: 25mm),
    header: none,
    footer: if show-git-stamp { align(right, git-stamp(size: 6pt, color: luma(160))) } else { none },
  )

  set text(font: font-sans, size: 11pt, lang: lang)
  set par(justify: false, leading: 0.65em)

  // Captioned tables taller than the text area break instead of overflowing;
  // see the note in report.typ for why this lives in the layout.
  show figure.where(kind: table): set block(breakable: true)

  // === Letterhead (top of page 1) ===
  letterhead(logo: logo, sender-name: sender-name, sender-address: sender-address, sender-phone: sender-phone, sender-email: sender-email, sender-url: sender-url)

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
    if city != none {
      if lang == "fr" { [#city, le ] } else { [#city, ] }
    }
    if lang == "de" {
      [#date.day(). #_month-names.de.at(date.month() - 1) #date.year()]
    } else if lang == "fr" {
      [#date.day() #_month-names.fr.at(date.month() - 1) #date.year()]
    } else {
      text(date.display("[month repr:long] [day], [year]"))
    }
    if reference != none {
      linebreak()
      text(size: 9pt, fill: luma(100))[Ref: #reference]
    }
    if the-doc-id != none {
      linebreak()
      text(size: 9pt, fill: luma(100))[Doc: #the-doc-id]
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
    text(weight: "bold", size: 10pt, if lang == "de" [Beilage(n):] else if lang == "fr" [Annexe(s) :] else [Enclosure(s):])
    for enc in enclosures {
      linebreak()
      [- #enc]
    }
  }

  // === CC ===
  if cc.len() > 0 {
    v(1em)
    text(weight: "bold", size: 10pt, if lang == "de" [Kopie an:] else if lang == "fr" [Copie à :] else [CC:])
    for recipient in cc {
      linebreak()
      [- #recipient]
    }
  }
}

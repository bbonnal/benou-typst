// Business letter layout — clean B&W, Swiss SN 010130 envelope window positioning

#import "../utils/branding.typ": default-logo
#import "../utils/document.typ": doc-identity, doc-meta
#import "../utils/letterhead.typ": letterhead
#import "../utils/theme.typ": ink, rule, styles
#import "../utils/typography.typ": font-sans
#import "../utils/versioning.typ": git-stamp
#import "../components/figures.typ": figure-rules

#let st = styles.letter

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
  let doc = doc-identity(
    id, code: code, uid: uid, year: year, revision: revision,
    date: date, default-type: "Letter", show-git: show-git,
  )
  let date = doc.date
  let the-doc-id = doc.id
  let show-git-stamp = doc.show-git

  set document(..doc-meta(
    title: if subject != none { subject } else { "Letter" },
    author: sender-name,
    doc-id: the-doc-id,
  ))
  // SN 010130 / DIN 5008 dimensions:
  // Address window on C5/6 envelope: left edge 20mm, top edge ~48mm, width 100mm, height 35mm
  // We position the address block so it falls inside the window after folding.
  // Top margin is 20mm (for letterhead area above), address block starts at ~45mm from page top.

  set page(
    paper: "a4",
    margin: st.margin,
    header: none,
    footer: if show-git-stamp { align(right, git-stamp(size: st.stamp, color: ink.quiet)) } else { none },
  )

  set text(font: font-sans, size: st.body, lang: lang)
  set par(justify: false, leading: 0.65em)

  show: figure-rules

  letterhead(logo: logo, sender-name: sender-name, sender-address: sender-address, sender-phone: sender-phone, sender-email: sender-email, sender-url: sender-url)

  // Fold marks for the C5/6 envelope: first fold 105mm from the top, second 210mm.
  place(top + left, dx: -25mm + 3mm, dy: 105mm - 20mm,
    line(length: 6mm, stroke: rule.hair + ink.line))
  place(top + left, dx: -25mm + 3mm, dy: 210mm - 20mm,
    line(length: 6mm, stroke: rule.hair + ink.line))

  // Recipient block — 45mm from the page top (25mm below the 20mm margin),
  // squarely in the envelope window zone (48-83mm), and the only thing in it.
  v(25mm)
  block(width: 90mm, height: 30mm, {
    if recipient-name != none { recipient-name; linebreak() }
    if recipient-address != none { recipient-address }
  })

  v(10mm)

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
      text(size: st.small, fill: ink.soft)[Ref: #reference]
    }
    if the-doc-id != none {
      linebreak()
      text(size: st.small, fill: ink.soft)[Doc: #the-doc-id]
    }
  }

  v(1em)

  if subject != none {
    text(weight: "bold", size: st.subject, subject)
    v(1em)
  }

  if salutation != none {
    salutation
    v(0.8em)
  }

  body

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
      text(size: st.signer, fill: ink.body, signer-title)
    }
  }

  // Enclosures and CC share a shape: a bold label, then one item per line.
  let listing(label, items) = {
    text(weight: "bold", size: st.label, label)
    for item in items {
      linebreak()
      [- #item]
    }
  }

  if enclosures.len() > 0 {
    v(2em)
    listing(
      if lang == "de" [Beilage(n):] else if lang == "fr" [Annexe(s) :] else [Enclosure(s):],
      enclosures,
    )
  }

  if cc.len() > 0 {
    v(1em)
    listing(
      if lang == "de" [Kopie an:] else if lang == "fr" [Copie à :] else [CC:],
      cc,
    )
  }
}

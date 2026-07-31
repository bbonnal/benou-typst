// Invoice / quote layout — clean B&W, Swiss conventions

#import "../utils/typography.typ": font-sans
#import "../utils/watermark.typ": draft-watermark
#import "../utils/letterhead.typ": letterhead
#import "../utils/versioning.typ": git-stamp, has-git, resolve-date, provenance-keywords
#import "../utils/docid.typ": format-doc-id, resolve-identity

#let default-logo = read("../assets/logo.pdf", encoding: none)

#let invoice(
  // Document type — frozen in .benou-id as "Invoice" or "Quote"; `benou retype
  // quote` switches a document over. `kind:` is the older spelling.
  kind: none,                        // "invoice" or "quote"
  date: auto,                        // auto → git commit date (via benou) or today
  due-date: none,                    // payment due date (invoice) or validity date (quote)
  reference: none,                   // customer PO or reference

  // Status
  draft: false,
  temporary: false,                  // proforma / temporary invoice

  // Sender
  sender-name: "Benou",
  sender-address: none,
  sender-phone: none,
  sender-email: none,
  sender-url: none,

  // Bank details
  iban: none,
  bank: none,
  bic: none,
  vat-number: none,

  // Recipient
  recipient-name: none,
  recipient-address: none,
  recipient-vat: none,

  // Items: array of dictionaries, each with:
  //   pos: position number (auto-numbered if none)
  //   description: content
  //   detail: optional detail text (smaller, below description)
  //   quantity: number
  //   unit: str ("pcs", "h", "kg", "m", "lot", etc.)
  //   unit-price: number
  //   discount: optional percentage (0.0 - 1.0)
  items: (),

  // Financial
  currency: "CHF",
  vat-rate: 8.1,                     // VAT percentage (Swiss standard 8.1%)
  show-vat: true,
  discount-label: none,              // global discount label
  global-discount: none,             // global discount amount (absolute)
  rounding: 0.05,                    // Swiss rounding (to nearest 5 Rappen)
  payment-terms: none,               // content or string
  notes: none,                       // additional notes at bottom

  // Quoting-specific
  quoted-invoice: none,              // reference to a quote this invoice is based on

  // Visual
  logo: default-logo,
  lang: "en",
  show-git: auto,

  // Document ID — frozen at creation in .benou-id (`id: toml(".benou-id")`);
  // the loose fields below are the older spelling of the same thing.
  id: none,
  code: none,
  uid: none,
  year: none,
  revision: none,

  body,
) = {
  let date = resolve-date(date)
  let show-git-stamp = if show-git == auto { has-git } else { show-git }
  // `kind` says the same thing as the frozen type in lowercase, so translate it
  // and let resolve-identity refuse a source that contradicts the record.
  let ident = resolve-identity(
    id, code: code, uid: uid, year: year,
    doc-type: if kind != none { if lower(kind) == "quote" { "Quote" } else { "Invoice" } },
    default-type: "Invoice",
    type-field: "kind",
  )
  let is-quote = ident.doc-type == "Quote"
  let the-doc-id = format-doc-id(
    code: ident.code, uid: ident.uid, year: ident.year, date: date,
    doc-type: ident.doc-type, abbrev: ident.abbrev, revision: revision,
  )
  let doc-title = if is-quote {
    if lang == "de" { "Offerte" }
    else if lang == "fr" { "Devis" }
    else { "Quotation" }
  } else {
    if temporary {
      if lang == "de" { "Proforma-Rechnung" }
      else if lang == "fr" { "Facture proforma" }
      else { "Proforma Invoice" }
    } else {
      if lang == "de" { "Rechnung" }
      else if lang == "fr" { "Facture" }
      else { "Invoice" }
    }
  }

  let due-label = if is-quote {
    if lang == "de" { "Gültig bis" }
    else if lang == "fr" { "Valable jusqu'au" }
    else { "Valid until" }
  } else {
    if lang == "de" { "Fällig am" }
    else if lang == "fr" { "Échéance" }
    else { "Due date" }
  }

  let watermark-bg = if draft { draft-watermark("DRAFT") }

  set document(
    title: if the-doc-id != none { doc-title + " " + the-doc-id } else { doc-title },
    author: if type(sender-name) == str { (sender-name,) } else { () },
    keywords: provenance-keywords(doc-id: the-doc-id),
  )

  set page(
    paper: "a4",
    margin: (left: 25mm, right: 20mm, top: 20mm, bottom: 25mm),
    background: watermark-bg,
    footer: context {
      let page-num = counter(page).get().first()
      let total = counter(page).final().first()
      line(length: 100%, stroke: 0.3pt + luma(200))
      v(0.2em)
      grid(
        columns: (1fr, auto, 1fr),
        align: (left, center, right),
        text(size: 7pt, fill: luma(120), {
          if sender-name != none { sender-name }
          if vat-number != none { [ | VAT: #vat-number] }
        }),
        text(size: 7pt, fill: luma(120), {
          if iban != none { [IBAN: #iban] }
          if show-git-stamp { linebreak(); git-stamp(size: 7pt, color: luma(120)) }
        }),
        text(size: 7pt, fill: luma(120))[#page-num / #total],
      )
    },
  )

  set text(font: font-sans, size: 10pt, lang: lang)
  set par(justify: false, leading: 0.6em)

  // Captioned tables taller than the text area break instead of overflowing;
  // see the note in report.typ for why this lives in the layout.
  show figure.where(kind: table): set block(breakable: true)

  // === Letterhead ===
  letterhead(logo: logo, sender-name: sender-name, sender-address: sender-address, sender-phone: sender-phone, sender-email: sender-email, sender-url: sender-url)

  v(8mm)

  // === Recipient and metadata side by side ===
  grid(
    columns: (1fr, auto),
    align: (left + top, right + top),
    // Recipient
    {
      if recipient-name != none { text(weight: "bold", recipient-name); linebreak() }
      if recipient-address != none { recipient-address }
      if recipient-vat != none {
        linebreak()
        text(size: 8pt, fill: luma(100))[VAT: #recipient-vat]
      }
    },
    // Metadata block
    {
      set text(size: 9pt)
      table(
        columns: (auto, auto),
        stroke: none,
        inset: (x: 6pt, y: 3pt),
        align: (right, left),
        text(fill: luma(100))[#doc-title Nr.], text(weight: "bold", if the-doc-id != none { the-doc-id } else { "---" }),
        text(fill: luma(100))[Date], text(date.display("[day].[month].[year]")),
        ..if due-date != none { (text(fill: luma(100), due-label), text(due-date.display("[day].[month].[year]"))) } else { () },
        ..if reference != none { (text(fill: luma(100))[Ref.], text(reference)) } else { () },
        ..if quoted-invoice != none { (text(fill: luma(100))[Quote ref.], text(quoted-invoice)) } else { () },
      )
    },
  )

  v(8mm)

  // === Document title ===
  text(size: 16pt, weight: "bold", doc-title)
  if the-doc-id != none { [ Nr. #the-doc-id] }
  v(1em)

  // === Additional body content (optional intro text) ===
  body

  if items.len() > 0 {
    v(0.5em)

    // === Helper: format amount, 2 decimals, Swiss grouping (12'500.00) ===
    let fmt(n) = {
      let s = str(calc.round(n * 100) / 100)
      let parts = s.split(".")
      let int-part = parts.at(0)
      let neg = int-part.starts-with("-")
      if neg { int-part = int-part.slice(1) }
      let digits = int-part.clusters()
      let grouped = ()
      let i = digits.len()
      while i > 0 {
        let start = calc.max(0, i - 3)
        grouped.push(digits.slice(start, i).join())
        i = start
      }
      int-part = grouped.rev().join("'")
      let dec = if parts.len() > 1 { parts.at(1) } else { "" }
      if dec.len() == 0 { dec = "00" } else if dec.len() == 1 { dec = dec + "0" }
      (if neg { "-" } else { "" }) + int-part + "." + dec
    }

    // === Items table ===
    let has-discount = items.any(item => item.at("discount", default: none) != none)

    let header-cells = (
      table.cell(text(weight: "bold")[Pos.]),
      table.cell(text(weight: "bold")[Description]),
      table.cell(text(weight: "bold")[Qty]),
      table.cell(text(weight: "bold")[Unit]),
      table.cell(text(weight: "bold")[Unit price]),
    )
    if has-discount {
      header-cells.push(table.cell(text(weight: "bold")[Disc.]))
    }
    header-cells.push(table.cell(text(weight: "bold")[Total]))

    let col-spec = if has-discount {
      (auto, 1fr, auto, auto, auto, auto, auto)
    } else {
      (auto, 1fr, auto, auto, auto, auto)
    }

    let item-cells = ()
    let subtotal = 0.0

    for (i, item) in items.enumerate() {
      let pos = item.at("pos", default: i + 1)
      let desc = item.at("description", default: "")
      let detail = item.at("detail", default: none)
      let qty = item.at("quantity", default: 1)
      let unit = item.at("unit", default: "")
      let price = item.at("unit-price", default: 0)
      let disc = item.at("discount", default: none)

      let line-total = float(qty) * float(price)
      if disc != none { line-total = line-total * (1.0 - float(disc)) }
      subtotal += line-total

      item-cells.push(str(pos))
      item-cells.push({
        desc
        if detail != none {
          linebreak()
          text(size: 8pt, fill: luma(100), detail)
        }
      })
      item-cells.push(str(qty))
      item-cells.push(unit)
      item-cells.push([#currency #fmt(float(price))])
      if has-discount {
        if disc != none {
          item-cells.push([#str(calc.round(float(disc) * 100))%])
        } else {
          item-cells.push([])
        }
      }
      item-cells.push(text(weight: "bold")[#currency #fmt(line-total)])
    }

    table(
      columns: col-spec,
      stroke: (x: none, y: 0.5pt + luma(200)),
      inset: (x: 6pt, y: 6pt),
      fill: (_, row) => if row == 0 { luma(240) } else { white },
      align: (center, left, center, center, right, ..if has-discount { (center,) }, right),
      ..header-cells,
      ..item-cells,
    )

    v(0.5em)

    // === Totals ===
    let totals-width = 55%

    let after-discount = subtotal
    if global-discount != none {
      after-discount = subtotal - float(global-discount)
    }

    let vat-amount = if show-vat { after-discount * vat-rate / 100.0 } else { 0.0 }
    let grand-total = after-discount + vat-amount

    // Swiss rounding (to nearest 5 Rappen)
    if rounding != none and rounding > 0 {
      grand-total = calc.round(grand-total / rounding) * rounding
    }

    align(right, block(width: totals-width, {
      table(
        columns: (1fr, auto),
        stroke: none,
        inset: (x: 6pt, y: 4pt),
        align: (left, right),
        [Subtotal], [#currency #fmt(subtotal)],
        ..if global-discount != none {
          let label = if discount-label != none { discount-label } else { "Discount" }
          (text(label), text[\- #currency #fmt(float(global-discount))])
        } else { () },
        ..if show-vat { ([VAT (#fmt(vat-rate)%)], [#currency #fmt(vat-amount)]) } else { () },
      )
      line(length: 100%, stroke: 1pt)
      table(
        columns: (1fr, auto),
        stroke: none,
        inset: (x: 6pt, y: 6pt),
        align: (left, right),
        text(weight: "bold", size: 12pt)[Total],
        text(weight: "bold", size: 12pt)[#currency #fmt(grand-total)],
      )
    }))
  }

  v(1em)

  // === Payment terms ===
  if payment-terms != none {
    text(weight: "bold", size: 9pt, if lang == "de" [Zahlungsbedingungen] else if lang == "fr" [Conditions de paiement] else [Payment terms])
    linebreak()
    text(size: 9pt, payment-terms)
    v(0.5em)
  }

  // === Bank details ===
  if iban != none or bank != none {
    text(weight: "bold", size: 9pt, if lang == "de" [Bankverbindung] else if lang == "fr" [Coordonnées bancaires] else [Bank details])
    v(0.2em)
    {
      set text(size: 9pt)
      if bank != none { [Bank: #bank]; linebreak() }
      if iban != none { [IBAN: #iban]; linebreak() }
      if bic != none { [BIC/SWIFT: #bic]; linebreak() }
      if sender-name != none { [Account holder: #sender-name] }
    }
    v(0.5em)
  }

  // === Notes ===
  if notes != none {
    v(0.5em)
    line(length: 100%, stroke: 0.3pt + luma(200))
    v(0.3em)
    set text(size: 8pt, fill: luma(100))
    notes
  }
}

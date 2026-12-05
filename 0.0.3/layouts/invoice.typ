// Invoice / quote layout — clean B&W, Swiss conventions

#import "../utils/branding.typ": default-logo
#import "../utils/watermark.typ": draft-watermark
#import "../utils/document.typ": doc-identity, doc-meta
#import "../utils/letterhead.typ": letterhead
#import "../utils/theme.typ": ground, ink, rule, styles
#import "../utils/typography.typ": font-sans
#import "../utils/versioning.typ": git-stamp
#import "../components/figures.typ": figure-rules
#import "../components/units.typ": group-digits

#let st = styles.invoice

// Money: always two decimals, integer part grouped Swiss-style (12'500.00).
// The grouping itself comes from components/units.typ, so the library has one
// digit-grouping implementation rather than two that could drift apart.
#let _money(n) = {
  let s = str(calc.round(n * 100) / 100)
  let parts = s.split(".")
  let int-part = parts.at(0)
  let neg = int-part.starts-with("-")
  if neg { int-part = int-part.slice(1) }
  int-part = group-digits(int-part, sep: "'")
  let dec = if parts.len() > 1 { parts.at(1) } else { "" }
  if dec.len() == 0 { dec = "00" } else if dec.len() == 1 { dec = dec + "0" }
  (if neg { "-" } else { "" }) + int-part + "." + dec
}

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
  // `kind` says the same thing as the frozen type in lowercase, so translate it
  // and let resolve-identity refuse a source that contradicts the record.
  let doc = doc-identity(
    id, code: code, uid: uid, year: year, revision: revision, date: date,
    doc-type: if kind != none { if lower(kind) == "quote" { "Quote" } else { "Invoice" } },
    default-type: "Invoice",
    type-field: "kind",
    show-git: show-git,
  )
  let date = doc.date
  let the-doc-id = doc.id
  let show-git-stamp = doc.show-git
  let is-quote = doc.doc-type == "Quote"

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

  set document(..doc-meta(
    title: if the-doc-id != none { doc-title + " " + the-doc-id } else { doc-title },
    author: sender-name,
    doc-id: the-doc-id,
  ))

  set page(
    paper: "a4",
    margin: st.margin,
    foreground: watermark-bg,
    footer: context {
      let page-num = counter(page).get().first()
      let total = counter(page).final().first()
      line(length: 100%, stroke: rule.fine + ink.hair)
      v(0.2em)
      grid(
        columns: (1fr, auto, 1fr),
        align: (left, center, right),
        text(size: st.footer, fill: ink.muted, {
          if sender-name != none { sender-name }
          if vat-number != none { [ | VAT: #vat-number] }
        }),
        text(size: st.footer, fill: ink.muted, {
          if iban != none { [IBAN: #iban] }
          if show-git-stamp { linebreak(); git-stamp(size: st.footer, color: ink.muted) }
        }),
        text(size: st.footer, fill: ink.muted)[#page-num / #total],
      )
    },
  )

  set text(font: font-sans, size: st.body, lang: lang)
  set par(justify: false, leading: 0.6em)

  show: figure-rules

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
        text(size: st.small, fill: ink.soft)[VAT: #recipient-vat]
      }
    },
    // Metadata block
    {
      set text(size: st.meta)
      table(
        columns: (auto, auto),
        stroke: none,
        inset: (x: 6pt, y: 3pt),
        align: (right, left),
        text(fill: ink.soft)[#doc-title Nr.], text(weight: "bold", if the-doc-id != none { the-doc-id } else { "---" }),
        text(fill: ink.soft)[Date], text(date.display("[day].[month].[year]")),
        ..if due-date != none { (text(fill: ink.soft, due-label), text(due-date.display("[day].[month].[year]"))) } else { () },
        ..if reference != none { (text(fill: ink.soft)[Ref.], text(reference)) } else { () },
        ..if quoted-invoice != none { (text(fill: ink.soft)[Quote ref.], text(quoted-invoice)) } else { () },
      )
    },
  )

  v(8mm)

  // === Document title ===
  text(size: st.title, weight: "bold", doc-title)
  if the-doc-id != none { [ Nr. #the-doc-id] }
  v(1em)

  // === Additional body content (optional intro text) ===
  body

  if items.len() > 0 {
    v(0.5em)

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
          text(size: st.small, fill: ink.soft, detail)
        }
      })
      item-cells.push(str(qty))
      item-cells.push(unit)
      item-cells.push([#currency #_money(float(price))])
      if has-discount {
        if disc != none {
          item-cells.push([#str(calc.round(float(disc) * 100))%])
        } else {
          item-cells.push([])
        }
      }
      item-cells.push(text(weight: "bold")[#currency #_money(line-total)])
    }

    table(
      columns: col-spec,
      stroke: (x: none, y: rule.base + ink.hair),
      inset: (x: 6pt, y: 6pt),
      fill: (_, row) => if row == 0 { ground.shade } else { white },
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
    let exact-total = after-discount + vat-amount

    // Swiss rounding (to nearest 5 Rappen)
    let grand-total = exact-total
    if rounding != none and rounding > 0 {
      grand-total = calc.round(grand-total / rounding) * rounding
    }

    // Rounding moves the total off the sum of the lines above it, by up to half
    // the rounding step — 2.5 Rappen on the Swiss default. Without a line for
    // it the printed column simply does not add up, which on a document someone
    // pays from is a defect, not a rounding detail. Compare the two-decimal
    // values actually printed, so the visible arithmetic closes exactly.
    let to-cents(x) = calc.round(x * 100) / 100
    let rounding-delta = to-cents(grand-total) - to-cents(exact-total)
    let rounding-label = if lang == "de" { "Rundung" } else if lang == "fr" { "Arrondi" } else { "Rounding" }

    align(right, block(width: totals-width, {
      table(
        columns: (1fr, auto),
        stroke: none,
        inset: (x: 6pt, y: 4pt),
        align: (left, right),
        [Subtotal], [#currency #_money(subtotal)],
        ..if global-discount != none {
          let label = if discount-label != none { discount-label } else { "Discount" }
          (text(label), text[\- #currency #_money(float(global-discount))])
        } else { () },
        ..if show-vat { ([VAT (#_money(vat-rate)%)], [#currency #_money(vat-amount)]) } else { () },
        ..if calc.abs(rounding-delta) >= 0.005 {
          (text(rounding-label), [#currency #_money(rounding-delta)])
        } else { () },
      )
      line(length: 100%, stroke: rule.bold)
      table(
        columns: (1fr, auto),
        stroke: none,
        inset: (x: 6pt, y: 6pt),
        align: (left, right),
        text(weight: "bold", size: st.total)[Total],
        text(weight: "bold", size: st.total)[#currency #_money(grand-total)],
      )
    }))
  }

  v(1em)

  // === Payment terms ===
  if payment-terms != none {
    text(weight: "bold", size: st.meta, if lang == "de" [Zahlungsbedingungen] else if lang == "fr" [Conditions de paiement] else [Payment terms])
    linebreak()
    text(size: st.meta, payment-terms)
    v(0.5em)
  }

  // === Bank details ===
  if iban != none or bank != none {
    text(weight: "bold", size: st.meta, if lang == "de" [Bankverbindung] else if lang == "fr" [Coordonnées bancaires] else [Bank details])
    v(0.2em)
    {
      set text(size: st.meta)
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
    line(length: 100%, stroke: rule.fine + ink.hair)
    v(0.3em)
    set text(size: st.small, fill: ink.soft)
    notes
  }
}

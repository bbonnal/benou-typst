# Benou — Comprehensive Typst Document Library

A modular Typst package providing 9 document layouts and a rich set of shared utilities for professional document production.

## Layouts

| Layout | Function | Description |
|--------|----------|-------------|
| **Report** | `report` | Technical report with title page, doc-ID system, headers/footers, watermarks, disclaimer |
| **Academic Paper** | `paper` | Single-column academic paper with abstract, keywords, bibliography |
| **IEEE Paper** | `ieee` | Double-column IEEE-style conference/journal paper |
| **Datasheet** | `datasheet` | Technical product datasheet with specs tables (B&W) |
| **Letter** | `letter` | Business letter, Swiss SN 010130 envelope window positioning (B&W) |
| **Invoice** | `invoice` | Invoice / quotation with itemized table, VAT, Swiss rounding (B&W) |
| **CV** | `cv` | Professional curriculum vitae with timeline entries and skill tags |
| **Book** | `book` | Multi-chapter book with front/back matter, running headers, TOC (B&W) |
| **Presentation** | `slides` | Slide deck with title slides, section dividers, and content slides |

## Quick Start

```typst
// Import a layout and any utilities you need
#import "@local/benou:0.0.2": report, styled-table, note

#show: report.with(
  title: "My Report",
  author: "Jane Doe",
  draft: true,
)

= Introduction

Your content here.

#styled-table(
  columns: (1fr, auto, auto),
  header: ([Metric], [Value], [Unit]),
  [Temperature], [23.4], [°C],
  [Humidity], [45.2], [%RH],
)

#note[This is an informational callout.]
```

## Installation

This is a local Typst package. To use it, create a symlink or copy the `0.0.2/` directory into your local Typst package directory:

**Linux / macOS:**
```sh
mkdir -p ~/.local/share/typst/packages/local/benou/
cp -r 0.0.2 ~/.local/share/typst/packages/local/benou/0.0.2
```

**Windows:**
```powershell
mkdir "$env:APPDATA\typst\packages\local\benou\" -Force
Copy-Item -Recurse 0.0.2 "$env:APPDATA\typst\packages\local\benou\0.0.2"
```

Then import with:
```typst
#import "@local/benou:0.0.2": report
```

Or use directly from the repository with `--root`:
```sh
typst compile --root 0.0.2 your-document.typ
```

## Layout Reference

### Report

Backward-compatible with the original `benou` template (v0.0.1). The `benou` name is kept as an alias.

```typst
#import "@local/benou:0.0.2": report  // or: benou (alias)

#show: report.with(
  title: "Quarterly Analysis",
  doc-type: "Technical Report",     // "Technical Report", "Datasheet", "Proposal", etc.
  author: "Benjamin Bonnal",
  date: datetime.today(),
  code: "BENOU",                    // doc-ID prefix
  subcode: "",                      // additional prefix segment
  sequence: 1,                      // auto-generates doc-ID: BENOU-2601TR
  year: none,                       // defaults to current year
  revision: 1,                      // appends " Rev.1" to doc-ID
  draft: false,                     // watermark
  confidential: false,              // watermark
  not-for-publication: false,       // notice in footer + title page
  deprecated: none,                 // none, true, or date string
  superseded: none,                 // none or doc-ID string
  no-disclaimer: false,             // suppress disclaimer page
  no-title-date: false,             // suppress date on title page
  short: false,                     // inline title, no chrome
  logo: default-logo,               // override logo (bytes)
  sub-logo: none,                   // secondary logo
  person-in-charge: none,
  accent: rgb("#2C5AA0"),
  company: "Benou",
  lang: "en",
)
```

### Academic Paper

```typst
#import "@local/benou:0.0.2": paper

#show: paper.with(
  title: "My Paper Title",
  authors: (
    (name: "Alice", affiliation: 1, email: "alice@example.org"),
    (name: "Bob", affiliation: 2),
  ),
  affiliations: ("University A", "University B"),
  abstract: [Your abstract here.],
  keywords: ("keyword1", "keyword2"),
  bibliography-file: "refs.bib",    // optional
  bibliography-style: "apa",        // "apa", "ieee", "chicago-author-date", etc.
  anonymous: false,                 // blind review mode
  draft: false,
  accent: rgb("#2C5AA0"),
)
```

### IEEE Paper

```typst
#import "@local/benou:0.0.2": ieee

#show: ieee.with(
  title: "My IEEE Paper",
  authors: (
    (name: "A. Author", affiliation: 1),
  ),
  affiliations: ("Institution, City, Country",),
  abstract: [Your abstract.],
  keywords: ("keyword1", "keyword2"),
  bibliography-file: "refs.bib",
  journal: "IEEE Transactions on ...",  // shown in header
  anonymous: false,
)
```

Two-column layout with IEEE heading conventions (Roman numeral sections, letter subsections).

### Datasheet

```typst
#import "@local/benou:0.0.2": datasheet, elec-table, abs-max-table

#show: datasheet.with(
  title: "BN-PART-100",
  subtitle: "Product Description",
  part-number: "BN-PART-100A",
  revision: "1.0",
  status: "Preliminary",            // "Preliminary", "Production", "Obsolete"
  key-specs: (
    (label: "Parameter", value: "Value"),
  ),
  features: ([Feature 1], [Feature 2]),
  applications: ([Application 1],),
)

// Electrical characteristics table
#elec-table((
  ([Parameter], [$V_"DD"$], [1.7], [3.3], [3.6], [V]),
))

// Absolute maximum ratings
#abs-max-table((
  ([Supply Voltage], [$V_"DD"$], [-0.3 to +4.0], [V]),
))
```

### Letter

```typst
#import "@local/benou:0.0.2": letter

#show: letter.with(
  sender-name: "Company SA",
  sender-address: [Street 1 \ 1000 City],
  sender-phone: "+41 21 123 45 67",
  sender-email: "info@company.ch",
  recipient-name: [Dr. Name],
  recipient-address: [Organization \ Street \ City],
  subject: [Re: Your inquiry],
  reference: "REF-2026-001",
  salutation: [Dear Dr. Name,],
  closing: [Yours sincerely,],
  signer-name: "Your Name",
  signer-title: "Title",
  enclosures: ("Document 1", "Document 2"),
  cc: ("Person A",),
  lang: "en",                       // "en", "fr", "de" — affects labels
)

Letter body text here.
```

Follows SN 010130 / DIN 5008 with fold marks for C5/6 envelopes. Clean B&W layout.

### Invoice / Quotation

```typst
#import "@local/benou:0.0.2": invoice

#show: invoice.with(
  kind: "invoice",                   // "invoice" or "quote"
  number: "2026-0042",
  date: datetime.today(),
  due-date: datetime(year: 2026, month: 5, day: 28),
  reference: "PO-12345",
  sender-name: "Company SA",
  sender-address: [Street 1 \ 1000 City],
  sender-phone: "+41 21 123 45 67",
  sender-email: "info@company.ch",
  iban: "CH93 0076 2011 6238 5295 7",
  bank: "Banque Cantonale Vaudoise",
  bic: "BCVLCH2LXXX",
  vat-number: "CHE-123.456.789 TVA",
  recipient-name: [Client Name],
  recipient-address: [Street \ City],
  items: (
    (
      description: [Service description],
      detail: [Optional detail line in smaller text],
      quantity: 10,
      unit: "h",
      unit-price: 150.00,
    ),
    (
      description: [Product],
      quantity: 2,
      unit: "pcs",
      unit-price: 450.00,
      discount: 0.10,                // 10% line discount
    ),
  ),
  currency: "CHF",
  vat-rate: 8.1,                     // Swiss standard rate
  show-vat: true,
  rounding: 0.05,                    // Swiss 5-Rappen rounding
  payment-terms: [Net 30 days.],
  quoted-invoice: "Q-2026-0038",     // reference to original quote
  draft: false,
  temporary: false,                  // true = proforma invoice
  lang: "en",                        // "en", "fr", "de"
)

Optional intro text before the items table.
```

Features: itemized table with position/description/qty/unit/price/discount/total columns, automatic subtotal/VAT/grand total calculation, Swiss 5-Rappen rounding, per-line discounts, global discount, draft/proforma modes, quote-to-invoice reference, bank details block, multilingual labels.

### Curriculum Vitae

```typst
#import "@local/benou:0.0.2": cv, cv-entry, cv-skills, cv-language

#show: cv.with(
  name: "Your Name",
  title: "Job Title",
  photo: none,                      // image bytes for portrait
  email: "you@example.org",
  phone: "+41 79 000 00 00",
  address: "City, Country",
  website: "yoursite.com",
  linkedin: "handle",
  github: "handle",
  accent: rgb("#2C5AA0"),
  sidebar: false,                   // true = two-column with sidebar
)

= Experience

#cv-entry(
  title: "Senior Engineer",
  organization: "Company",
  location: "City",
  start-date: "2020",
  end-date: "Present",
  description: [
    - Achievement 1
    - Achievement 2
  ],
)

= Skills

#cv-skills("Skill 1", "Skill 2", "Skill 3")

= Languages

#cv-language("English", "Native")
#cv-language("French", "Fluent", detail: "C1")
```

### Book

```typst
#import "@local/benou:0.0.2": book, epigraph

#show: book.with(
  title: "Book Title",
  subtitle: "A Subtitle",
  author: "Author Name",
  publisher: "Publisher",
  isbn: "978-0-000000-00-0",
  edition: "First Edition",
  dedication: [To someone special.],
  paper: "a4",                      // "a4", "a5", "us-letter"
  two-sided: true,                  // mirror margins for binding
  toc: true,
  toc-depth: 3,
  bibliography-file: none,
)

= Chapter Title

#epigraph(
  [A wise quote.],
  attribution: [Author, Year],
)

Chapter content here.
```

Chapters start on recto pages (two-sided mode). Running headers show chapter/section names.

### Presentation

```typst
#import "@local/benou:0.0.2": slides, slide, two-col-slide, quote-slide

#show: slides.with(
  title: "Presentation Title",
  subtitle: "Subtitle",
  author: "Presenter Name",
  event: "Conference 2026",
  aspect-ratio: "16-9",             // "16-9" or "4-3"
  accent: rgb("#2C5AA0"),
)

= Section Title              // section divider slide (accent bg)

== Slide Title                // content slide (white bg)

- Bullet point 1
- Bullet point 2

== Two Column Example

#two-col-slide(none, [Left content], [Right content])

#quote-slide(
  [A memorable quote.],
  attribution: [Speaker],
)
```

Level-1 headings create section divider slides. Level-2 headings create content slides (each triggers a new page).

## Utility Reference

### Tables

```typst
#import "@local/benou:0.0.2": styled-table, kv-table, status-table,
                                compact-table, wide-table, scell

// Styled table with alternating rows
#styled-table(
  columns: (1fr, auto, auto),
  header: ([Name], [Value], [Unit]),
  [Row 1], [42], [mm],
  [Row 2], [17], [mm],
  accent: rgb("#2C5AA0"),
  caption: [Optional figure caption.],
)

// Key-value table
#kv-table(
  data: (("Key 1", "Value 1"), ("Key 2", "Value 2")),
  // or: data: (Key1: "Value 1", Key2: "Value 2"),
)

// Status table with colored cells
#status-table(
  columns: (1fr, auto, auto),
  header: ([Test], [Result], [Status]),
  [Test A], [Pass], scell([OK], status: "pass"),
  [Test B], [Fail], scell([NG], status: "fail"),
)

// Compact table (8pt, tight)
#compact-table(
  columns: 6 * (auto,),
  header: ([A], [B], [C], [D], [E], [F]),
  ..range(18).map(i => [#i]),
)

// Wide table with auto-chunking
#wide-table(
  first-column-header: [Characteristic],
  headers: range(20).map(i => [M#(i+1)]),
  rows: (range(20).map(i => [#calc.round(calc.sin(i) * 100) / 100]),),
  row-names: ([Measurement],),
  cols-per-table: 10,
)
```

### Figures

```typst
#import "@local/benou:0.0.2": fig, side-by-side, fig-grid

// Captioned figure
#fig(
  image("photo.png", width: 80%),
  caption: [A descriptive caption.],
)

// Side-by-side
#side-by-side(
  image("left.png"),
  image("right.png"),
  captions: ([Left caption], [Right caption]),
  caption: [Overall caption],
  gap: 1em,
)

// Figure grid
#fig-grid(
  figures: (image("a.png"), image("b.png"), image("c.png"), image("d.png")),
  captions: ("(a) First", "(b) Second", "(c) Third", "(d) Fourth"),
  columns: 2,
  caption: [Grid of results.],
)
```

### Code Blocks

```typst
#import "@local/benou:0.0.2": code-block, icode

// Syntax-highlighted code block
#code-block(
  ```python
  def greet(name: str) -> str:
      return f"Hello, {name}!"
  ```,
  caption: [A Python function.],
)

// Or from a string
#code-block(
  "SELECT * FROM sensors WHERE active = true;",
  lang: "sql",
)

// Inline code
The function #icode[greet()] returns a greeting string.
```

### Callouts

```typst
#import "@local/benou:0.0.2": note, warning, tip, important, caution

#note[Informational note — blue accent.]

#warning[Warning — something to watch out for.]

#tip[A helpful tip — green accent.]

#important[Important information — purple accent.]

#caution[Danger zone — red accent.]

// Custom callout
#import "@local/benou:0.0.2": callout
#callout(kind: "note", title: "Custom Title", accent: rgb("#ff6600"))[
  Custom callout with overridden color.
]
```

### Layout Helpers

```typst
#import "@local/benou:0.0.2": two-column, margin-note, hrule

// Temporary two-column block
#two-column(gutter: 1.5em)[
  Left column content flows here...

  And continues on the right...
]

// Margin note
Some body text here.
#margin-note[This appears in the right margin.]

// Horizontal rule
#hrule()

// Rule with centered label
#hrule(label: [Section Break], accent: rgb("#2C5AA0"))
```

### Color Utilities

```typst
#import "@local/benou:0.0.2": accent-palette, status-color, status-colors

// Generate a full palette from one accent color
#let pal = accent-palette(rgb("#2C5AA0"))
// pal.base, pal.dark, pal.light, pal.border, pal.subtle, pal.tint

// Map status to color
#let color = status-color("pass")   // green
#let color = status-color(2)        // orange (warn)
#let color = status-color("fail")   // red

// Direct access
#status-colors.success  // rgb("#6FCF97")
#status-colors.warning  // rgb("#F2994A")
#status-colors.error    // rgb("#EB5757")
```

### Font Stacks

```typst
#import "@local/benou:0.0.2": font-sans, font-serif, font-mono

// Use in any layout or standalone document
#set text(font: font-sans)    // Source Sans 3/Pro -> Noto Sans -> Liberation Sans
#set text(font: font-serif)   // Linux Libertine -> Libertinus Serif -> New Computer Modern -> Times
#set text(font: font-mono)    // Fira Code -> Source Code Pro -> Noto Sans Mono -> Courier New
```

## Project Structure

```
0.0.2/
  typst.toml                    Package manifest
  lib.typ                       Entrypoint (re-exports everything)
  assets/logo.pdf               Default Benou logo
  utils/
    colors.typ                  Accent palette, status colors
    typography.typ              Cross-platform font stacks
  components/
    tables.typ                  5 table variants + cell helpers
    figures.typ                 Figure wrappers and grids
    code.typ                    Code blocks and inline code
    callouts.typ                Admonition boxes
    layout.typ                  Two-column, margin notes, rules
  layouts/
    report.typ                  Technical report
    paper.typ                   Academic paper (single-column)
    ieee.typ                    IEEE paper (double-column)
    datasheet.typ               Product datasheet
    letter.typ                  Business letter
    invoice.typ                 Invoice / quotation
    cv.typ                      Curriculum vitae
    book.typ                    Multi-chapter book
    slides.typ                  Presentation slides
  examples/
    example-{layout}.typ        One example per layout
```

## Cross-Platform Fonts

All layouts use fallback font stacks to work across operating systems. If the preferred font is not installed, Typst automatically tries the next one in the list:

| Stack | Preference Order |
|-------|-----------------|
| Sans | Source Sans 3 > Source Sans Pro > Noto Sans > Liberation Sans |
| Serif | Linux Libertine > Libertinus Serif > New Computer Modern > Times New Roman |
| Mono | Fira Code > Source Code Pro > Noto Sans Mono > Courier New |

For best results, install [Source Sans 3](https://fonts.google.com/specimen/Source+Sans+3) and [Linux Libertine](https://sourceforge.net/projects/linuxlibertine/).

## Building Examples

```sh
# Compile all examples
for f in 0.0.2/examples/example-*.typ; do
  typst compile --root 0.0.2 "$f"
done

# Watch a specific example
typst watch --root 0.0.2 0.0.2/examples/example-report.typ
```

## License

MIT

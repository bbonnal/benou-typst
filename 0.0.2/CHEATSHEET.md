# Benou Typst Library — Cheatsheet

Import: `#import "lib.typ": ...` (or `#import "@preview/benou:0.0.2": ...` when published).

All layouts use `#show: layout.with(...)` to configure, then standard Typst content follows. Components inherit the layout's accent color automatically — no need to pass `accent:` unless overriding.

---

## Layouts

### Report
```typst
#import "lib.typ": report
#show: report.with(
  title: "My Report",
  author: "Name",
  doc-type: "Technical Report",  // or "Documentation", "Proposal", etc.
  code: "PROJ",
  sequence: 1,
  revision: 1,
  draft: false,       // adds DRAFT watermark
  accent: rgb("#2C5AA0"),
)
= Section Heading
Content here.
```

### Paper (single-column academic)
```typst
#import "lib.typ": paper
#show: paper.with(
  title: "Paper Title",
  authors: ((name: "A. Author", affiliation: 1, email: "a@b.com"),),
  affiliations: ("University X",),
  abstract: [Abstract text.],
  keywords: ("kw1", "kw2"),
  accent: rgb("#1a5276"),
)
```

### IEEE (double-column)
```typst
#import "lib.typ": ieee
#show: ieee.with(
  title: "Paper Title",
  authors: ((name: "A. Author", affiliation: 1),),
  affiliations: ("University X",),
  abstract: [Abstract text.],
  keywords: ("kw1", "kw2"),
  journal: "IEEE Trans. on ...",
)
```

### Slides
```typst
#import "lib.typ": slides, grid-slide, highlight-box, speaker-note
#show: slides.with(
  title: "Deck Title",
  subtitle: "Subtitle",
  author: "Name",
  date: datetime(year: 2026, month: 1, day: 15),
  event: "Conference Name",
  accent: rgb("#2C5AA0"),
  notes: false,  // set true to show speaker notes
)
= Section Divider          // level-1 heading → full-color section slide
== Slide Title             // level-2 heading → content slide with title bar
- Bullet point
- Another point
```

### Letter
```typst
#import "lib.typ": letter
#show: letter.with(
  sender-name: "Company",
  sender-address: [Street \ City],
  sender-email: "email@example.com",
  recipient-name: [Dr. Name],
  recipient-address: [Company \ Street \ City],
  subject: [Subject Line],
  salutation: [Dear Dr. Name,],
  closing: [Yours sincerely,],
  signer-name: "Name",
  lang: "en",  // "de", "fr"
)
Letter body text.
```

### Invoice
```typst
#import "lib.typ": invoice
#show: invoice.with(
  kind: "invoice",    // or "quote"
  number: "2026-001",
  date: datetime(year: 2026, month: 1, day: 15),
  due-date: datetime(year: 2026, month: 2, day: 15),
  sender-name: "Company", sender-address: [Address],
  sender-email: "email@co.com",
  iban: "CH93 ...", bank: "Bank Name",
  recipient-name: [Client], recipient-address: [Address],
  items: (
    (description: [Service A], detail: [Details], quantity: 2, unit: "h", unit-price: 150.00),
    (description: [Service B], quantity: 1, unit: "lot", unit-price: 500.00, discount: 0.10),
  ),
  currency: "CHF",
  vat-rate: 8.1,
  payment-terms: [Net 30 days.],
)
```

### Datasheet
```typst
#import "lib.typ": datasheet, elec-table, abs-max-table
#show: datasheet.with(
  title: "Part Name",
  part-number: "PN-001",
  revision: "1.0",
  status: "Preliminary",
  key-specs: ((label: "Voltage", value: "3.3V"), (label: "Current", value: "10mA")),
  features: ([Low power], [Small package]),
  applications: ([IoT], [Sensors]),
)
```

### CV
```typst
#import "lib.typ": cv, cv-entry, cv-skill-group, cv-language
#show: cv.with(
  name: "Full Name",
  title: "Job Title",
  email: "email@example.com",
  phone: "+41 ...",
)
= Experience
#cv-entry(title: "Role", organization: "Company", start-date: "2020", end-date: "Present", description: [- Did X \ - Did Y])
= Skills
#cv-skill-group("Languages", "Python", "Rust", "Go")
#cv-language("English", "Native")
```

### Book
```typst
#import "lib.typ": book, epigraph
#show: book.with(
  title: "Book Title",
  subtitle: "Subtitle",
  author: "Name",
  publisher: "Publisher",
  toc: true,
)
= Chapter One
#epigraph([A quote.], attribution: [Author])
Chapter content.
```

---

## Tables — Which one?

| Function | Use when | Simplest call |
|----------|----------|--------------|
| `styled-table` | General data table | `styled-table(header: ([A], [B]), [a1], [b1])` |
| `kv-table` | Key-value / properties | `kv-table(data: (key: "val", k2: "v2"))` |
| `status-table` | Pass/warn/fail cells | `status-table(header: (...), ..., scell([OK], status: "pass"))` |
| `compact-table` | Dense numeric data | `compact-table(header: ([A], [B]), [a1], [b1])` |
| `wide-table` | >10 columns (auto-chunks) | See datasheet example |

**Columns are auto-inferred from header.** You don't need `columns:` unless you want custom widths.

```typst
// Minimal table — just header + rows
#styled-table(
  header: ([Name], [Value], [Unit]),
  [Voltage], [3.3], [V],
  [Current], [10], [mA],
)

// With caption (wraps in figure, auto-numbered)
#styled-table(
  header: ([Name], [Value]),
  [A], [1],
  caption: [My table caption.],
)

// Key-value table from a dictionary
#kv-table(data: (
  "Part number": "BN-001",
  "Revision": "2.1",
  "Status": "Production",
))

// Status table with colored cells
#status-table(
  header: ([Test], [Result]),
  [Voltage], scell([Pass], status: "pass"),
  [Current], scell([Fail], status: "fail"),
  [Temp], scell([Warning], status: "warn"),
)
```

---

## Figures

```typst
// Single figure with caption
#fig(image("plot.png"), caption: [Description.])

// With explicit width
#fig(image("photo.jpg"), caption: [A photo.], width: 70%)

// Two images side by side
#side-by-side(
  image("a.png"), image("b.png"),
  captions: ("Left caption", "Right caption"),
  caption: [Overall caption.],
)

// Grid of N figures
#fig-grid(
  figures: (image("a.png"), image("b.png"), image("c.png")),
  captions: ("A", "B", "C"),
  columns: 3,
  caption: [Grid caption.],
)

// Academic subfigures with (a), (b) numbering
#subfigure(image("a.png"), caption: [Variant A])

// Supported formats: PNG, JPG, SVG, PDF (not TIFF)
```

---

## Equations

Numbered automatically in report, paper, ieee, and book layouts.

```typst
// Display equation (auto-numbered)
$ e^(i pi) + 1 = 0 $

// Labeled equation + cross-reference
$ integral_(-infinity)^(infinity) e^(-x^2) dif x = sqrt(pi) $ <eq:gauss>
As shown in @eq:gauss, ...

// Disable numbering for a layout
#show: paper.with(equation-numbering: none)
```

---

## Code

```typst
// Code block with syntax highlighting
#code-block(
  "def hello():\n    print('world')",
  lang: "python",
)

// With line numbers
#code-block("x = 1\ny = 2\nz = x + y", lang: "python", line-numbers: true)

// With highlighted lines
#code-block("line 1\nline 2\nline 3", highlight-lines: (2,))

// With caption (wraps in figure)
#code-block("SELECT * FROM t", lang: "sql", caption: [Query.])

// Inline code
Use the #icode[config.yaml] file to set thresholds.
```

---

## Callouts

```typst
#note[Informational note.]
#warning[Something to watch out for.]
#tip[Helpful suggestion.]
#important[Critical information.]
#caution[Dangerous operation.]

// Custom styling
#callout([Custom content.], kind: "note", title: "Custom Title", accent: red)
```

---

## Layout Helpers

```typst
// Two-column text
#two-column[Content that flows across two columns.]

// Horizontal rule with label
#hrule()
#hrule(label: "Section Break")
#hrule(label: "Part 2", accent: blue)

// Margin note (positioned in page margin)
Some text here.#margin-note[Side note in the margin.]
```

---

## Slide Types

```typst
// Standard content slides use headings:
= Section Title        // full-color section divider
== Slide Title         // content slide with underline

// Explicit slide with background image
#slide(title: "My Slide", background: "photo.jpg")[
  Slide content here.
]

// Two-column slide
#two-col-slide(title: "Comparison",
  [Left column content],
  [Right column content],
)

// Grid slide (2x2, 3-col, etc.)
#grid-slide(title: "Overview", columns: 2,
  [Top left], [Top right],
  [Bottom left], [Bottom right],
)

// Image slide
#image-slide(image("photo.png"), caption: "Photo caption", title: "Title")

// Quote slide
#quote-slide([The quote text.], attribution: [Author Name])

// Section divider (explicit, same as = heading)
#section-slide("Section Title")

// Title slide mid-deck
#title-slide(title: "New Section", subtitle: "Details")

// Emphasis box (for key points)
#highlight-box(title: "Key Takeaway")[
  The main point you want the audience to remember.
]

// Speaker note (visible only when notes: true on slides layout)
#speaker-note[Remind audience about the demo.]
```

---

## Theorems & Proofs (academic)

```typst
// Enable section-based numbering (apply once at top of document)
#show: thm-rules

= Introduction

#definition(title: "Convergence")[
  A sequence $(a_n)$ converges to $L$ if for every $epsilon > 0$...
]

#theorem(title: "Squeeze Theorem")[
  If $a_n <= b_n <= c_n$ and $lim a_n = lim c_n = L$, then $lim b_n = L$.
]

#proof[
  Let $epsilon > 0$. Since $a_n -> L$...
]

#lemma[Every bounded monotone sequence converges.]
#proposition[If $f$ is continuous on $[a,b]$, then $f$ is bounded.]
#corollary[A continuous function on a closed interval attains its bounds.]
#example[Consider $a_n = 1/n$...]
#remark[The converse does not hold in general.]

// Optional: explicit accent override
#theorem(accent: red)[Content.]
```

Available: `theorem`, `definition`, `lemma`, `proposition`, `corollary`, `example` (all numbered), `remark` (unnumbered), `proof` (QED symbol).

---

## Algorithm / Pseudocode

```typst
#algorithm(caption: [Binary Search],
  ..algo-func("BinarySearch", [$A$, $"target"$], (
    [Let $"low" arrow.l 0$, $"high" arrow.l |A| - 1$],
    ..algo-while([$"low" lt.eq "high"$], (
      [Let $"mid" arrow.l floor(("low" + "high") / 2)$],
      ..algo-if([$A["mid"] = "target"$], (
        ..algo-return[$"mid"$],
      ), else-body: (
        [$"low" arrow.l "mid" + 1$],
      )),
    )),
    ..algo-return[$-1$ #algo-comment[not found]],
  )),
)

// Without line numbers
#algorithm(line-numbers: false, ..algo-line([Initialize $x = 0$]))
```

Helpers: `algo-func`, `algo-if` (with `else-body:`), `algo-for`, `algo-while`, `algo-return`, `algo-line`, `algo-comment`.

---

## SI Units & Quantities

```typst
// Quantity (number + unit)
#qty(4.7, "kOhm")         // → 4.7 kΩ
#qty(9.81, "m s^{-2}")    // → 9.81 m·s⁻²
#qty(25, "degC")           // → 25 °C
#qty(100, "MHz")           // → 100 MHz

// Unit alone
#unit("kg m s^{-2}")       // → kg·m·s⁻²
#unit("kg m s^{-2}", per: "slash")  // → kg·m/s²

// Number formatting (thin-space thousands separator)
#num(12345.678)            // → 12 345.678
#num(-1234567)             // → −1 234 567
```

Supported units: all 7 SI base units, Hz, N, Pa, J, W, V, F, Ω, dB, eV, bar, L, rad, deg, °C, etc.
Prefixes: T, G, M, k, h, da, d, c, m, μ, n, p, f, a.

---

## Glossary / Acronyms

```typst
// Define entries (top of document)
#glossary-entry("cpu", "CPU", "Central Processing Unit", description: [The main processor.])
#glossary-entry("gpu", "GPU", "Graphics Processing Unit")

// Reference in text — first use auto-expands
The #gls("cpu") handles general tasks.     // → "Central Processing Unit (CPU)"
Later, the #gls("cpu") delegates work.     // → "CPU"

// Force long/short form
#gls("cpu", long: true)   // always expand
#gls("cpu", long: false)  // always short

// Plural
#glspl("cpu")              // → "CPUs" (appends "s")

// Print glossary table (typically at end of document)
#print-glossary()
#print-glossary(show-description: false)  // 2-column variant
```

---

## Badges & Pills

```typst
// Filled badge (white text on colored background)
#badge[Active]
#badge(color: rgb("#1A7F37"))[Passed]
#badge(color: rgb("#CF222E"))[Failed]

// Outlined pill (light background, colored border)
#pill[Typst]
#pill(color: rgb("#8250DF"))[Beta]
```

---

## Blockquote

```typst
#blockquote(attribution: [Albert Einstein])[
  Imagination is more important than knowledge.
]

// Without attribution
#blockquote[A simple quote block.]
```

---

## Checklist

```typst
#checklist(
  check[Write unit helpers],
  check[Write badge helpers],
  check(done: false)[Write documentation],
  check(done: false)[Publish package],
)

// Plain content items are treated as unchecked
#checklist([Item A], [Item B])
```

---

## Progress Bar

```typst
#progress-bar(75, label: [75%])
#progress-bar(30, max: 100, accent: rgb("#1A7F37"))
#progress-bar(100, label: [Done!])
```

---

## Timeline

```typst
#timeline((
  timeline-entry([2024-Q1], [Project kickoff], description: [Planning and requirements.]),
  timeline-entry([2024-Q2], [v0.0.1 release]),
  timeline-entry([2024-Q3], [v0.0.2 development], description: [8 layouts.]),
))
```

---

## Color System

All components inherit the layout's `accent:` color automatically. To override per-component:

```typst
#styled-table(accent: red, header: ..., ...)
#code-block("...", accent: green)
```

To read/set the theme programmatically:
```typst
// Inside a context block
#context {
  let current = get-accent()
}
// Set a new theme color
#set-accent(rgb("#FF6600"))
```

The `accent-palette(color)` function derives 6 shades from any color:
`base`, `dark`, `light`, `border`, `subtle`, `tint`.

---

## Fonts

Three font stacks are exported: `font-sans`, `font-serif`, `font-mono`. Override with:
```typst
#set text(font: font-mono)
```

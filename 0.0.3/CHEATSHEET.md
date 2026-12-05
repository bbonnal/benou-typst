# Benou Typst Library — Cheatsheet

Import: `#import "@local/benou:0.0.3": ...` (or `#import "lib.typ": ...` from inside the package).

All layouts use `#show: layout.with(...)` to configure, then standard Typst content follows. Components inherit the layout's accent color automatically — no need to pass `accent:` unless overriding.

Build with the `benou` CLI so the PDF carries git provenance: `benou compile <file>` / `benou watch <file>` / `benou release <file>` (strict: clean tree + tag). Scaffold with `benou new <type> [name]` — the type (`benou -h` lists them) picks the layout. Layouts default `date: auto` — the file's last-commit date when built through `benou`, today otherwise.

The doc-ID fields — type, code, year, uid — are frozen at creation in the document's `.benou-id` and read from there with `id: toml(".benou-id")`, so they are not written in the source at all. `benou retype <type>` changes the type. Passing them by hand (`uid:`, `code:`, `doc-type:`, `kind:`) still works for sources written without a record, but a value that contradicts one is an error.

---

## Layouts

### Report
```typst
#import "@local/benou:0.0.3": report
#show: report.with(
  id: toml(".benou-id"),  // frozen: type, code, year, uid
  title: "My Report",
  author: "Name",
  revision: 1,
  draft: false,       // adds DRAFT watermark
  heading-numbering: "1.1",  // numbered sections (default: none)
  lang: "en",         // "en" | "fr" | "de" — translates all built-in chrome
  keywords: ("thermal", "qualification"),   // + doc-ID and commit, via pdfinfo

  // Front matter, each independent
  toc: true,
  list-of-figures: true,
  list-of-tables: true,
  list-of-listings: true,
  approval: (         // → an "Approval" page of sign-off rows
    (role: "Prepared by", name: "B. Bonnal", date: "2026-09-04"),
    (role: "Approved by", name: "M. Dupont"),      // date left blank to sign
  ),
  todo-summary: true, // → an "Open Points" page listing every #todo[..]
)
= Section Heading
Content here.
```

### Slides
```typst
#import "@local/benou:0.0.3": slides, grid-slide, highlight-box, speaker-note
#show: slides.with(
  title: "Deck Title",
  subtitle: "Subtitle",
  author: "Name",
  date: datetime(year: 2026, month: 1, day: 15),
  event: "Conference Name",
  notes: false,  // set true to show speaker notes
)
= Section Divider          // level-1 heading → full-color section slide
== Slide Title             // level-2 heading → content slide with title bar
- Bullet point
- Another point
```

### Letter
```typst
#import "@local/benou:0.0.3": letter
#show: letter.with(
  sender-name: "Company",
  sender-address: [Street \ City],
  sender-email: "email@example.com",
  recipient-name: [Dr. Name],
  recipient-address: [Company \ Street \ City],
  city: "Renens",   // → "Renens, le 17 juillet 2026" (fr) / "Renens, July 17, 2026"
  subject: [Subject Line],
  salutation: [Dear Dr. Name,],
  closing: [Yours sincerely,],
  signer-name: "Name",
  lang: "en",  // "de", "fr"
)
Letter body text.
```

### CV
```typst
#import "@local/benou:0.0.3": cv, cv-entry, cv-skill-group, cv-language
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

### Invoice
```typst
#import "@local/benou:0.0.3": invoice
#show: invoice.with(
  id: toml(".benou-id"),  // frozen: invoice or quote (`benou retype quote`), code, year, uid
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
  rounding: 0.05,        // Swiss 5-Rappen rounding; set to none to disable
  payment-terms: [Net 30 days.],
)
```

Subtotal, VAT and total are computed from `items`. When `rounding` moves the
total off the sum of the lines above it, a **Rounding** row is printed for the
difference, so the visible column always adds up.

---

## Tables — Which one?

| Function | Use when | Simplest call |
|----------|----------|--------------|
| `styled-table` | General data table | `styled-table(header: ([A], [B]), [a1], [b1])` |
| `kv-table` | Key-value / properties | `kv-table((key: "val", k2: "v2"))` |
| `status-table` | Pass/warn/fail cells | `status-table(header: (...), ..., scell([OK], "good"))` |
| `compact-table` | Dense numeric data | `compact-table(header: ([A], [B]), [a1], [b1])` |
| `wide-table` / `split-table` | >10 columns (auto-chunks) | See below |

**Columns are auto-inferred from header.** You don't need `columns:` unless you want custom widths.

```typst
// Minimal table — just header + rows
#styled-table(
  header: ([Name], [Value], [Unit]),
  [Voltage], [3.3], [V],
  [Current], [10], [mA],
)

// With caption (auto-numbered figure) + trailing label → referenceable
#styled-table(
  header: ([Name], [Value]),
  [A], [1],
  caption: [My table caption.],
) <tab:params>
See @tab:params.

// Key-value table — pass a dictionary (order preserved) or (key, value) pairs,
// positionally or as data:
#kv-table((
  "Part number": "BN-001",
  "Revision": "2.1",
  "Status": "Production",
))

// Status cells — both call forms work; vocabulary: good/pass, warn, bad/fail
#status-table(
  header: ([Test], [Result]),
  [Voltage], scell([Pass], "good"),
  [Current], scell([Fail], "bad"),
  [Temp], scell([Warning], status: "warn"),
)

// Wide measurement table split into chunks, with status colours:
#split-table(
  "Char.",                              // repeated first-column header
  ("P1", "P2", "P3", "P4"),             // one column per part
  (
    ([0.70], [0.71], [0.69], [0.75]),   // one row per characteristic
    ([1.20], [1.21], [1.19], [1.22]),
  ),
  ("Ø ext.", "Pitch"),                  // row names
  status: (                             // optional: "good" | "warn" | "bad" | none
    ("good", "good", "warn", "bad"),
    ("good", "good", "good", "good"),
  ),
  cols-per-table: 10,
  caption: [Measurements.],
) <tab:meas>
```

---

## Figures

```typst
// Single figure with caption + label → referenceable
#fig(image("plot.png"), caption: [Description.]) <fig:plot>
See @fig:plot.

// With explicit width
#fig(image("photo.jpg"), caption: [A photo.], width: 70%)

// SCALING A SCHEMATIC BY A FIXED FACTOR (1px lines -> 3px lines)
//
// Do NOT reach for `scale()` here — it does not hold line width constant, which
// is the whole point. `width: auto` means "natural size, shrunk to fit the
// container", and `scale(f)` lays its child out in region ÷ f, so any image
// wider than region ÷ f is shrunk by f then scaled back up — landing at
// container width for EVERY f. Two consequences, both silent:
//   1. the factor stops mattering: at a 451pt text block, scale 300% and 200%
//      both render 451 x 281.875pt, byte-identical (true scaling survives only
//      while f <= region / natural-width, so small factors do work);
//   2. worse, the EFFECTIVE factor becomes container ÷ natural-width, which
//      differs per file — so two schematics both drawn with 1px lines come out
//      at different weights. Measured, same 217pt cell, both at scale 300%:
//      a 100px-wide canvas gave 2.160pt, a 400px-wide one gave 0.600pt.
//
// Use `schematic` instead: it measures true natural size and sets an explicit
// width, which defeats shrink-to-fit. Default factor is 1 — natural size, minus
// the shrink-to-fit. It takes the image, not a path — like fig() and subfig()
// (a path inside the package would resolve against the package, not your
// document).
#fig(schematic(image("schematic.svg")), caption: [x1, canvas size irrelevant.])
#fig-grid(
  subfig(schematic(image("a.svg")), caption: [Left.]),
  subfig(schematic(image("b.svg"), factor: 2), caption: [Right.]),
  caption: [Both panels — but see the factor caveat below.],
)
// Verified: 100px and 400px canvases both place through schematic() at CTM 0.75,
// so both render a 1px stroke at 0.75pt — identical, fig-grid cells included.

// Doing it by hand instead, if you want no helper: SVG px are read at 96 dpi
// (1px = 0.75pt), so natural width = viewBox × 0.75pt and a factor-N width is
// viewBox × 0.75pt × N. A 400px viewBox at x1 = 300pt, at x3 = 900pt.
#fig(image("schematic.svg", width: 300pt), caption: [x1 of a 400px viewBox.])

// Overflow is real and silent whenever the result exceeds the 451pt text block
// (A4 − 1in margins) — Typst does not warn. At the default x1 that means a
// viewBox <= 601px, and <= 289px per cell in a 2-up fig-grid; raise the factor
// and those limits fall proportionally (x3 of a 400px viewBox is 900pt, well off
// the page). Note the tension: changing `factor:` on the figures that don't fit
// puts their line weight back out of step with the rest, which is the thing
// schematic() exists to prevent — so the real fix is one canvas convention at
// drawing time, and a single factor for the whole document.
// A 1px stroke lands at 0.75pt under x1; benou's own rules are all 0.5pt.

// `reflow: true` matters whenever you DO use scale() (on non-image content):
// without it the layout reserves the unscaled box — 187.5pt while the ink runs
// 562.5pt tall — and the art overprints whatever follows.

// Related panels → ONE figure number + a joint caption. Each cell is a
// `subfig`, auto-lettered (a), (b), … (the counter resets per grid). To
// reference a single panel, write that cell as a content block with a label —
// @fig:pair-left then renders "Figure N(a)" (report layout):
#fig-grid(
  [#subfig(image("left.png"), caption: [Left thing.]) <fig:pair-left>],
  subfig(image("right.png"), caption: [Right thing.]),
  caption: [What the pair shows together.],
) <fig:pair>

// More than two panels — just add cells (default 2 columns):
#fig-grid(
  subfig(image("a.png"), caption: [Stage one.]),
  subfig(image("b.png"), caption: [Stage two.]),
  subfig(image("c.png"), caption: [Stage three.]),
  columns: 3,
  caption: [Every stage under one number.],
) <fig:wall>

// Legacy named form (hand-written letters, no subfig cells) still works
#fig-grid(
  figures: (image("a.png"), image("b.png")),
  captions: ("A", "B"),
  caption: [Grid caption.],
)

// Two images side by side (unnumbered panels)
#side-by-side(
  image("a.png"), image("b.png"),
  captions: ("Left caption", "Right caption"),
  caption: [Overall caption.],
)

// Supported formats: PNG, JPG, SVG, PDF (not TIFF)
```

---

## Equations

Numbered automatically in the report layout.

```typst
// Display equation (auto-numbered)
$ e^(i pi) + 1 = 0 $

// Labeled equation + cross-reference
$ integral_(-infinity)^(infinity) e^(-x^2) dif x = sqrt(pi) $ <eq:gauss>
As shown in @eq:gauss, ...

// Disable numbering for a layout
#show: report.with(equation-numbering: none)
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

// With caption (auto-numbered "Listing") + label → referenceable
#code-block(```sql
SELECT * FROM t
```, caption: [Query.]) <lst:query>
See @lst:query.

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

// Optional title on any of them
#note(title: [Definition])[A titled note.]
#warning(title: [Limitation])[A titled warning.]

// Custom styling
#callout([Custom content.], kind: "note", title: "Custom Title", accent: red)

// Any icon in the callout label, or none at all
#callout([Body.], kind: "note", icon: "star", title: [Highlight])
#note(title: none)[No label at all.]

// Loudest step: inverted title band (no named wrapper)
#callout([Body.], tier: "stop", title: [Do not do this])
```

---

## Icons

Monochrome glyphs from the vendored Nerd Font — no external package, no
colour to lose on a B&W printer. All ~10 400 icons in the font are reachable
by the name the [Nerd Fonts cheat sheet](https://www.nerdfonts.com/cheat-sheet)
gives them, so browse there and paste what it says.

```typst
#icon("nf-cod-warning")           // any name off the cheat sheet
#icon("cod-warning")              // the "nf-" is optional
#icon("warning")                  // or a benou alias, table below
#icon("check", fill: luma(120))   // any colour; default is the current ink
#icon("git", size: 1.6em)         // relative to surrounding text

#icons                            // the aliases, each an nf- name
```

To change the icon on a callout, edit the right-hand side of its alias in
`components/icons.typ` — the codepoints live in the generated
`data/nerd-glyphs.json`, and nothing else refers to them. Rebuild that file
with `python3 0.0.2/data/generate-nerd-glyphs.py` after bumping the font.

| Group | Aliases |
|-------|-------|
| Callouts | `note`, `info`, `important`, `tip`, `idea`, `warning` |
| Status | `check`, `cross`, `pending`, `blocked`, `question`, `star`, `star-empty`, `flag`, `bullet`, `plus`, `minus` |
| Documents | `file`, `files`, `folder`, `book`, `pdf`, `print`, `attach`, `pencil`, `quote`, `search`, `table`, `chart`, `image`, `link`, `calendar`, `clock` |
| Contact | `mail`, `phone`, `web`, `location`, `person`, `company` |
| Engineering | `git`, `branch`, `commit`, `tag`, `terminal`, `code`, `bug`, `package`, `database`, `cloud`, `lock`, `key`, `gear`, `shield` |
| Business | `invoice`, `money`, `euro`, `legal`, `handshake`, `briefcase` |
| Arrows | `arrow-right`, `arrow-left`, `arrow-up`, `arrow-down`, `chevron`, `sync`, `history`, `download`, `upload` |
| Misc | `bell`, `eye`, `eye-off`, `heart`, `home`, `leaf` |

---

## Layout Helpers

```typst
// Two-column text
#two-column[Content that flows across two columns.]

// Horizontal rule with label
#hrule()
#hrule(label: "Section Break")
#hrule(label: "Part 2", accent: luma(120))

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

## SI Units & Quantities

```typst
// Quantity (number + unit)
#qty(4.7, "kOhm")         // → 4.7 kΩ
#qty(9.81, "m s^{-2}")    // → 9.81 m·s⁻²
#qty(25, "degC")           // → 25 °C
#qty(100, "MHz")           // → 100 MHz
#qty(12.5, "um")           // → 12.5 µm ("u" works as micro prefix)

// Unit alone
#unit("kg m s^{-2}")       // → kg·m·s⁻²
#unit("kg m s^{-2}", per: "slash")  // → kg·m/s²

// Number formatting (thin-space thousands separator)
#num(12345.678)            // → 12 345.678
#num(-1234567)             // → −1 234 567

// Magnitudes typst reprs in e-notation come out as a power of ten
#num(1e-7)                 // → 1 × 10⁻⁷
#qty(6.022e23, "mol^{-1}") // → 6.022 × 10²³ mol⁻¹

// A whole float drops the ".0" that only marked its type; pass a STRING to
// control the digits exactly (keeps trailing zeros, no repr in the way)
#num(1500.0)               // → 1 500
#num("1500.0")             // → 1 500.0
```

Supported units: all 7 SI base units, Hz, N, Pa, J, W, V, F, Ω, dB, eV, bar, L, rad, deg, °C, etc.
Prefixes: T, G, M, k, h, da, d, c, m, μ, n, p, f, a.

---

## Appendices

One show rule, once, after the body. Sections letter from A; figures, tables,
listings and equations restart inside each appendix and carry its letter, so an
appendix can be added or moved without renumbering the body. References follow
automatically because these are the real counters.

```typst
= Conclusions          // body section

#show: appendix

= Test bench           // → "Appendix A  Test bench"
#fig(image("a.svg"), caption: [Bench.]) <fig:bench>   // → Figure A.1
#fig(image("b.svg"), caption: [Wiring.]) <fig:wiring> // → Figure A.2

= Raw data             // → "Appendix B  Raw data"
#fig(image("c.svg"), caption: [Trace.]) <fig:trace>   // → Figure B.1
#styled-table(.., caption: [Log.]) <tab:raw>          // → Table B.1

See @fig:bench and @tab:raw.   // → "Figure A.1", "Table B.1"
```

The word follows `lang:` ("Annexe", "Anhang"). Override it with
`#show: appendix.with(label: "Annex")`, or `label: none` for a bare "A".

---

## Wide Content — Landscape Pages

A4 minus 1in margins leaves 451pt; a wide table does not fit, and shrinking it
is how a data table becomes unreadable. `landscape[..]` rotates one page and
hands the document back to portrait. Paper, margins, header and footer all carry
over — only the orientation changes.

```typst
= Measurements
The full matrix is in @tab:wide.        // heading + prose stay portrait

#landscape[
  #compact-table(.., caption: [Every channel.]) <tab:wide>
]

#landscape(margin: 1cm)[ .. ]           // bleed page: chrome dropped (see below)
#landscape(margin: 2cm, chrome: true)[ .. ]   // keep header/footer, if they fit
```

Put the heading **before** the call. A level-1 heading *inside* the block fires
the report's own page break and leaves an empty landscape page in front of it.

Passing `margin:` also drops the running header and footer. They live *in* the
margin, so a 1cm margin draws them off the edge of the page, clipped mid-glyph.
`chrome: true` keeps them and needs roughly 2cm to be safe.

---

## Sign-off

```typst
#signatures(
  (role: "Prepared by", name: "B. Bonnal", date: "2026-09-04"),
  (role: "Reviewed by", name: "M. Dupont"),      // blank date = sign by hand
  (role: "Approved by", name: "A. Meier"),
  height: 1.4cm,             // room to sign
  caption: [Sign-off.],      // optional → a numbered table
) <tab:signoff>
```

Column headings follow `lang:`. The report's `approval:` parameter renders the
same block as an "Approval" page in the front matter.

---

## Draft Markers

```typst
#todo[Confirm the calibration date with the lab.]
#todo(kind: "CHECK")[Is 8.1% still the right VAT rate?]

#todo-list()        // every marker, with its page — or "No open points."
```

Markers are **always visible**, never hidden outside draft builds: one that
disappears when `draft:` goes false is one that ships. Switch on the report's
`todo-summary: true` to get them collected in the front matter, and let
`benou release` be the gate.

---

## Languages

`lang: "en" | "fr" | "de"` translates every word benou prints on its own behalf
— front-matter headings, revision-history and sign-off column headers, the
title-page notices, the disclaimer heading, and "Appendix". Typst localises what
it owns from the same setting, so figure and table supplements come out as
`Tableau` / `Tabelle` without being asked.

```typst
#show: report.with(lang: "fr", ..)   // the only line that changes

// A document can use the same table for chrome of its own
#context t-auto("appendix")          // → "Annexe" in a French document
#t("de", "contents")                 // → "Inhaltsverzeichnis"
```

Adding a language is one entry with the same keys in `utils/i18n.typ`; a missing
key falls back to English rather than failing, so a partial translation builds.

---

## Color System

Layout chrome is B&W (default accent is `black`). Semantic elements (callouts, status cells) use the **benou palette**.

### Benou Palette

```typst
palette.black       // #000000
palette.blue        // #0658CF
palette.green       // #28B464
palette.dark-gray   // #333333
palette.warm-gray   // #706C61
palette.purple      // #B446A7
palette.red         // #CE2A07
palette.light-gray  // #D6D5D0
palette.yellow      // #E7E65A
palette.white       // #FFFFFF
```

Softer variants (for secondary use):
```typst
palette-soft.salmon  // #f57f6c
palette-soft.green   // #52b87a
palette-soft.amber   // #d99530
palette-soft.sky     // #7fb6ed
palette-soft.pink    // #f88aaf
palette-soft.cyan    // #32c5d2
```

### Plot Colors (for charts, graphs, data series)

```typst
// 8-color cycle: blue, red, green, purple, amber, cyan, pink, yellow
#plot-colors        // array, use plot-colors.at(i) or cycle with calc.rem

// Example with cetz or manual drawing
#for (i, series) in data.enumerate() {
  let color = plot-colors.at(calc.rem(i, plot-colors.len()))
  // draw with color
}
```

### Accent Override

```typst
// Override at layout level
#show: report.with(accent: palette.blue)

// Override per component
#styled-table(accent: palette.red, header: ..., ...)
```

The `accent-palette(color)` function derives 6 shades from any color:
`base`, `dark`, `light`, `border`, `subtle`, `tint`.

---

## Fonts

Two font stacks are exported: `font-sans`, `font-mono`. Override with:
```typst
#set text(font: font-mono)
```

---

## Theme Tokens

The greyscale, the stroke weights and the per-layout metrics are public as
`theme`, so content you write yourself can match the library's chrome instead of
guessing at it. `get-accent()` reads whatever accent the layout was given.

```typst
theme.ink.strong  .deep .label .body .frame .soft .muted .dim .quiet .line .hair
theme.ground.page .tint .shade          // the three fills the chrome uses
theme.rule.hair .fine .base .mark .bold .bar .heavy .edge   // stroke weights
theme.styles.report .slides .letter .cv .invoice            // margins + type scale

// A box that sits in the page rather than on it
#context block(
  width: 100%, inset: 10pt,
  fill: theme.ground.tint,
  stroke: (left: theme.rule.edge + get-accent()),
)[Matches the built-in callouts and code blocks.]

#theme.styles.report.h1     // → 16pt
```

Restyling the whole library — a fork with different metrics or a different
greyscale — is an edit to `utils/theme.typ` alone; only a structural change
needs to touch `layouts/`.

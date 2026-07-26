# Benou — Simple Typst Document Library

Five document layouts and the shared components they need, in minimal black & white. Simple to use, complete for the basics.

## Layouts

| Layout | Function | Description |
|--------|----------|-------------|
| **Report** | `report` | Technical report with title page, doc-ID, headers/footers, revision history, watermarks |
| **Slides** | `slides` | Presentation deck driven by headings, with divider/quote/grid slide helpers |
| **Letter** | `letter` | Business letter, Swiss SN 010130 envelope window positioning, fold marks |
| **CV** | `cv` | Compact curriculum vitae with entries, skill groups, and languages |
| **Invoice** | `invoice` | Invoice / quotation with itemized table, VAT, Swiss 5-Rappen rounding |

All layouts share the same chrome: black & white by default (`accent: black`), the doc-ID system (`code` + `sequence` → `BENOU-26-0001-TR`), git provenance via the `benou` CLI, and multilingual labels (`lang: "en" | "fr" | "de"` where it matters).

## Quick Start

Scaffold a ready-to-edit document (also drops a `CLAUDE.md` that points tools
and agents at the cheatsheet):

```sh
benou new report my-report      # or: slides | letter | cv | invoice
benou watch my-report.typ       # rebuild on save
```

Or by hand:

```typst
#import "@local/benou:0.0.2": report, styled-table, note

#show: report.with(
  title: "My Report",
  author: "Jane Doe",
  draft: true,
)

= Introduction

Your content here.

#styled-table(
  header: ([Metric], [Value], [Unit]),
  [Temperature], [23.4], [°C],
  [Humidity], [45.2], [%RH],
)

#note[This is an informational callout.]
```

For the full authoring syntax — tables, figures, code blocks, callouts, units, slide types — see [`0.0.2/CHEATSHEET.md`](0.0.2/CHEATSHEET.md). Each layout's complete argument list is at the top of its source file in [`0.0.2/layouts/`](0.0.2/layouts/), and [`0.0.2/examples/`](0.0.2/examples/) has one worked example per layout.

## Installation

This is a local Typst package. Copy (or symlink) the `0.0.2/` directory into your local Typst package directory:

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

## Layout Reference

### Report

Backward-compatible with the original `benou` template (v0.0.1) — the `benou` name is kept as an alias.

```typst
#import "@local/benou:0.0.2": report

#show: report.with(
  title: "Quarterly Analysis",
  doc-type: "Technical Report",     // sets the TR in the doc-ID
  author: "Jane Doe",
  code: "BENOU",                    // doc-ID prefix
  uid: "K7X2QF",                    // baked by `benou new` → BENOU-26-K7X2QF-TR
  revision: 1,                      // → …-TR-R1
  draft: false,                     // DRAFT watermark
  confidential: false,              // CONFIDENTIAL watermark
  toc: true,
  introduction: [Optional introduction page.],
  revision-history: (
    (rev: "1.0", date: "2026-01-15", author: "JD", description: "First release"),
  ),
  bibliography-file: none,          // e.g. "refs.bib"
)
```

Also available: `short: true` (inline title, no title page or chrome), `not-for-publication`, `deprecated` / `superseded` notices, `disclaimer: true` (opt-in notice; pass content to reword it), `illustration` (title-page image), `equation-numbering`, `heading-numbering: "1.1"` (sections are unnumbered by default), `logo` / `sub-logo`.

### Slides

```typst
#import "@local/benou:0.0.2": slides

#show: slides.with(
  title: "Presentation Title",
  subtitle: "Subtitle",
  author: "Presenter",
  event: "Conference 2026",
  aspect-ratio: "16-9",             // or "4-3"
  notes: false,                     // true shows #speaker-note[..] blocks
)

= Section Title    // full-color section divider slide
== Slide Title     // content slide
- Bullet point
```

Slide helpers: `slide`, `title-slide`, `section-slide`, `two-col-slide`, `grid-slide`, `image-slide`, `quote-slide`, `highlight-box`, `speaker-note`.

### Letter

```typst
#import "@local/benou:0.0.2": letter

#show: letter.with(
  sender-name: "Company SA",
  sender-address: [Street 1 \ 1000 City],
  sender-email: "info@company.ch",
  recipient-name: [Dr. Name],
  recipient-address: [Organization \ Street \ City],
  subject: [Re: Your inquiry],
  salutation: [Dear Dr. Name,],
  closing: [Yours sincerely,],
  signer-name: "Your Name",
  signer-title: "Title",
  enclosures: ("Document 1",),
  cc: ("Person A",),
  lang: "en",                       // "en", "fr", "de" — affects labels
)

Letter body text here.
```

Follows SN 010130 / DIN 5008: the recipient block lands in the C5/6 envelope window, with fold marks on the left edge. Supports `signature-image`, `reference`, `sender-url`, and `city:` for the Swiss place-before-date line ("Renens, le 17 juillet 2026" — month names are localized for `fr`/`de`).

### CV

```typst
#import "@local/benou:0.0.2": cv, cv-entry, cv-skill-group, cv-language

#show: cv.with(
  name: "Your Name",
  title: "Job Title",
  photo: none,                      // path to a portrait image
  email: "you@example.org",
  phone: "+41 79 000 00 00",
  address: "City, Country",
  website: "yoursite.com",
  linkedin: "handle",
  github: "handle",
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

#cv-skill-group("Languages", "Python", "Rust", "Go")
#cv-skills("Tag 1", "Tag 2")        // pill-style tags

= Languages

#cv-language("English", "Native")
#cv-language("French", "Fluent", detail: "C1")
```

### Invoice / Quotation

```typst
#import "@local/benou:0.0.2": invoice

#show: invoice.with(
  kind: "invoice",                   // "invoice" or "quote"
  uid: "M4TWR8",                     // → doc-ID BENOU-26-M4TWR8-IN
  date: datetime.today(),
  due-date: datetime(year: 2026, month: 5, day: 28),
  sender-name: "Company SA",
  sender-address: [Street 1 \ 1000 City],
  iban: "CH93 0076 2011 6238 5295 7",
  bank: "Banque Cantonale Vaudoise",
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
  rounding: 0.05,                    // Swiss 5-Rappen rounding
  payment-terms: [Net 30 days.],
  lang: "en",                        // "en", "fr", "de"
)

Optional intro text before the items table.
```

Subtotal, VAT, and grand total are computed automatically; per-line and global discounts, draft/proforma modes, quote-to-invoice references, and a bank details block are supported.

## Components

Shared across all layouts; they pick up the layout's accent automatically.

| Group | Functions |
|-------|-----------|
| Tables | `styled-table`, `kv-table`, `status-table`, `compact-table`, `wide-table` / `split-table`, `scell` |
| Figures | `fig`, `subfig`, `fig-grid`, `side-by-side` |
| Code | `code-block`, `icode` |
| Callouts | `note`, `warning`, `tip`, `important`, `callout` |
| Icons | `icon`, `icons` |
| Layout | `two-column`, `margin-note`, `hrule` |
| Units | `qty`, `unit`, `num` |
| Colors | `palette`, `palette-soft`, `plot-colors`, `accent-palette`, `status-color` |
| Fonts | `font-sans`, `font-mono`, `font-icons` |

Tables, figures, and code blocks with a `caption:` become numbered, referenceable figures — add a trailing label (`<tab:x>`, `<fig:x>`, `<lst:x>`) and reference with `@tab:x`. In a `fig-grid`, panels are auto-lettered (a), (b), … under one figure number, and a labelled panel referenced with `@fig:x-a` renders "Figure N(a)".

See the [cheatsheet](0.0.2/CHEATSHEET.md) for copy-paste syntax of every component.

## Project Structure

```
0.0.2/
  typst.toml                    Package manifest
  lib.typ                       Entrypoint — the public API
  CHEATSHEET.md                 Copy-paste authoring reference
  assets/logo.pdf               Default Benou logo (+ sample images)
  layouts/
    report.typ                  Technical report
    slides.typ                  Presentation slides
    letter.typ                  Business letter
    cv.typ                      Curriculum vitae
    invoice.typ                 Invoice / quotation
  components/
    tables.typ                  Table variants + status cells
    figures.typ                 Figures, subfigures, grids
    code.typ                    Code blocks and inline code
    callouts.typ                Admonition boxes
    icons.typ                   Nerd Font icons, by cheat-sheet name
    layout.typ                  Two-column, margin notes, rules
    units.typ                   SI quantities and number formatting
  data/
    nerd-glyphs.json            Generated glyph name → codepoint + ink width
    generate-nerd-glyphs.py     Rebuild it after bumping the font
  utils/
    colors.typ                  Benou palette, accent derivation, status colors
    typography.typ              Font stacks
    letterhead.typ              Shared letter/invoice letterhead
    watermark.typ               DRAFT/CONFIDENTIAL overlay
    versioning.typ              Git build-stamp inputs
    docid.typ                   Doc-ID generation
  examples/
    example-{layout}.typ        One example per layout
    example-helpers.typ         Component tour
benou                           CLI: new / compile / watch / release / manual / cheatsheet
MANUAL.md                       Usage manual, written by hand (`benou manual`)
templates/                      Scaffolds used by `benou new`
fonts/                          Vendored Source Sans 3 + JetBrainsMono NF (OFL)
tests/smoke.sh                  End-to-end CLI + provenance test suite
preview-all.sh                  Compile all examples into one HTML preview
editors/
  nvim/benou-typst.lua          Neovim kit (tinymist LSP, preview, snippets)
  snippets/typst.json           Template snippets (VSCode format)
```

## The `benou` CLI

The `benou` script (repo root) wraps `typst` so every PDF is traceable to a
commit:

```sh
benou new <layout> [name]     # scaffold a doc dir (-c CODE for a custom ID prefix)
benou compile                 # one-shot build with git provenance → out/
benou watch                   # rebuild on save (git info frozen at start)
benou release                 # strict build: clean tree + tag required
benou manual                  # print the usage manual (--path for the file)
benou cheatsheet              # print the authoring reference (--path for the file)
```

`MANUAL.md` (repo root) is the usage manual — written by hand, for humans
first; the toolchain only prints it, never generates it.

`benou new report thermal-analysis` scaffolds one directory per document,
prefixed by its layout so a folder of documents sorts by type:

```
report-thermal-analysis/
  thermal-analysis.typ        The source
  .gitignore                  out/
  assets/                     Inputs, split by role — not by file format:
    figures/                    anything embedded (svg, pdf, png, jpg)
    data/                       anything parsed (csv, json, toml)
    bib/refs.yml                anything cited (Hayagriva), papers filed
    bib/papers/<citekey>.pdf    next to their citekey
  out/                        Every build product (gitignored)
```

Letters, CVs and invoices get a lean tree (just `assets/` + `out/`). When
scaffolding outside a git repository, `new` runs `git init` and makes the
initial commit — provenance is git-based, so every document is traceable
from its first build. Inside a document directory, `compile`/`watch`/
`release` need no file argument: they find the single `.typ`, write to
`out/`, and `release` names the artifact `out/<name>-<tag>.pdf` so a
deliverable stays self-identifying after it leaves the directory. Loose
`.typ` files outside a document directory build exactly as before (PDF next
to the source).

What `compile` injects (as `--input` flags the layouts read):

- `git-hash`, `git-short`, `git-branch`, `git-tag` — HEAD of the *document's*
  repo (resolved from the input file's directory, not the cwd).
- `git-date` — the last-commit date **of the input file itself**, so each
  document in a repo carries its own date. Layouts default `date: auto`,
  which prints this instead of the build day; pass an explicit `date:` to
  override.
- `git-dirty` — `true` when `git status --porcelain` reports anything
  (untracked inputs count; this build's own output PDF is excluded). Renders
  as a `*` after the hash.

It also sets `SOURCE_DATE_EPOCH` to the HEAD commit timestamp, so the same
commit produces a **byte-identical PDF**, and the layouts embed the doc-ID +
full hash into the PDF keywords (`pdfinfo` recovers provenance even if the
footer is hidden).

`release` is the enforcement point: it refuses dirty trees and untagged
commits (`--allow-untagged` to override), and builds **hermetically** — only
the vendored `fonts/` plus typst's embedded fonts, no system fonts
(`--system-fonts` to opt out) — so a deliverable PDF can always be
regenerated, byte for byte, from its commit on any machine.

Outside a git repo (or through a plain `typst compile`) the inputs default
away, `date: auto` falls back to today, and the stamp is simply omitted.

To put `benou` on PATH, symlink it (or add a shim in your dotfiles bin):

```sh
ln -s ~/.local/share/typst/packages/local/benou/benou ~/.local/bin/benou
```

## Editor Integration (neovim)

`editors/nvim/benou-typst.lua` is a self-contained lazy.nvim spec: tinymist
LSP (completion, diagnostics, typstyle formatting), `<leader>tv` live browser
preview with cursor sync, `<leader>tp` to pin the main file, `<leader>tc` to
build the git-stamped PDF via the `benou` CLI, and the template
snippets (`fig`, `grid`, `tab`, `kv`, `eq`, `note`, `warn`, `icon`, …). Requires
neovim ≥ 0.11.

```sh
ln -s ~/.local/share/typst/packages/local/benou/editors/nvim/benou-typst.lua \
      ~/.config/nvim/lua/plugins/
```

See `editors/nvim/README.md` for setup and troubleshooting.

## Fonts

Both primary fonts — Source Sans 3 (`font-sans`) and JetBrainsMono NF
(`font-mono`) — are **vendored** in `fonts/` (SIL OFL, license texts
included), and the `benou` CLI always passes `--font-path fonts/`, so
documents render identically on any machine with the package installed.
`benou release` goes further and ignores system fonts entirely. Under plain
`typst compile` the stacks fall back to whatever is installed (`font-mono`
falls back to typst's embedded DejaVu Sans Mono).

## Building Examples & Tests

```sh
# End-to-end test of the CLI + provenance features (run after any change)
tests/smoke.sh

# Compile all examples into a single HTML preview page
./preview-all.sh

# Or compile one example directly
typst compile --root 0.0.2 0.0.2/examples/example-report.typ

# Watch while editing
typst watch --root 0.0.2 0.0.2/examples/example-report.typ
```

## License

MIT

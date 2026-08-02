// benou — simple Typst document library
// Five layouts (report, slides, letter, cv, invoice) plus the shared
// components they are meant to be used with. This file is the public API.

// Backward compat: #import "...": benou still works
#import "layouts/report.typ": report as benou

// Layouts
#import "layouts/report.typ": report
#import "layouts/slides.typ": slides, slide, title-slide, section-slide, two-col-slide, image-slide, quote-slide, grid-slide, highlight-box, speaker-note
#import "layouts/letter.typ": letter
#import "layouts/cv.typ": cv, cv-entry, cv-sub-entry, cv-skills, cv-skill-group, cv-language
#import "layouts/invoice.typ": invoice

// Tables
#import "components/tables.typ": styled-table, kv-table, status-table, wide-table, split-table, compact-table, scell

// Figures
#import "components/figures.typ": fig, subfig, fig-grid, side-by-side, schematic

// Code
#import "components/code.typ": code-block, icode

// Callouts
#import "components/callouts.typ": callout, note, warning, tip, important

// Icons
#import "components/icons.typ": icon, icons

// Layout helpers
#import "components/layout.typ": two-column, margin-note, hrule

// Units and quantities
#import "components/units.typ": qty, unit, num

// Colors and fonts
#import "utils/colors.typ": palette, palette-soft, plot-colors, accent-palette, status-color, status-colors
#import "utils/typography.typ": font-sans, font-mono, font-icons

// Git traceability (populated by the `benou` CLI)
#import "utils/versioning.typ": git-stamp, git-info, has-git

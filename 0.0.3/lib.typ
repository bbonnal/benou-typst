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
#import "components/tables.typ": styled-table, kv-table, status-table, wide-table, split-table, compact-table, scell, signatures

// Figures
#import "components/figures.typ": fig, subfig, fig-grid, side-by-side, schematic

// Code
#import "components/code.typ": code-block, icode

// Callouts
#import "components/callouts.typ": callout, note, warning, tip, important, todo, todo-list

// Icons
#import "components/icons.typ": icon, icons

// Layout helpers
#import "components/layout.typ": two-column, margin-note, hrule, landscape, appendix

// Units and quantities
#import "components/units.typ": qty, unit, num

// Built-in strings (en/fr/de), for documents that add chrome of their own
#import "utils/i18n.typ": t, t-auto

// Colors and fonts
#import "utils/colors.typ": palette, palette-soft, plot-colors, accent-palette, status-color, status-colors
#import "utils/typography.typ": font-sans, font-mono, font-icons

// The layout's accent, for content a document defines itself: a custom box can
// read `get-accent()` and match the built-in components instead of guessing.
#import "utils/colors.typ": get-accent, set-accent

// Design tokens (theme.ink, theme.ground, theme.rule, theme.styles), bound as a
// module rather than spread loose — `rule` and `ink` are names a document is
// entitled to use for its own things.
#import "utils/theme.typ"

// Git traceability (populated by the `benou` CLI)
#import "utils/versioning.typ": git-stamp, git-info, has-git

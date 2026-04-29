// benou — comprehensive Typst document library
// Version 0.0.2

// Backward compat: #import "...": benou still works
#import "layouts/report.typ": report as benou

// Layouts
#import "layouts/report.typ": report
#import "layouts/datasheet.typ": datasheet, elec-table, abs-max-table, timing-table
#import "layouts/letter.typ": letter
#import "layouts/invoice.typ": invoice
#import "layouts/cv.typ": cv, cv-entry, cv-sub-entry, cv-skills, cv-skill-group, cv-language
#import "layouts/slides.typ": slides, slide, title-slide, section-slide, two-col-slide, image-slide, quote-slide, grid-slide, highlight-box, speaker-note

// Components
#import "components/tables.typ": styled-table, kv-table, status-table, wide-table, compact-table, scell, header-cell
#import "components/figures.typ": fig, side-by-side, fig-grid, subfigure
#import "components/code.typ": code-block, icode
#import "components/callouts.typ": callout, note, warning, tip, important, caution
#import "components/layout.typ": two-column, margin-note, hrule
#import "components/theorems.typ": thm-rules, theorem, definition, lemma, proposition, corollary, proof, example, remark
#import "components/algorithm.typ": algorithm, algo-func, algo-if, algo-for, algo-while, algo-return, algo-line, algo-comment
#import "components/units.typ": qty, unit, num
#import "components/glossary.typ": glossary-entry, gls, glspl, print-glossary
#import "components/badges.typ": badge, pill
#import "components/blocks.typ": blockquote, checklist, check, progress-bar, timeline, timeline-entry

// Utils
#import "utils/colors.typ": palette, palette-soft, plot-colors, accent-palette, status-color, status-colors, get-accent, set-accent
#import "utils/typography.typ": font-sans, font-mono
#import "utils/versioning.typ": git-stamp, git-info, has-git
#import "utils/docid.typ": format-doc-id, type-abbrevs

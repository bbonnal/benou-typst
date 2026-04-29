// benou — comprehensive Typst document library
// Version 0.0.2

// Backward compat: #import "...": benou still works
#import "layouts/report.typ": report as benou

// Layouts
#import "layouts/report.typ": report
#import "layouts/paper.typ": paper
#import "layouts/ieee.typ": ieee
#import "layouts/datasheet.typ": datasheet, elec-table, abs-max-table, timing-table
#import "layouts/letter.typ": letter
#import "layouts/invoice.typ": invoice
#import "layouts/cv.typ": cv, cv-entry, cv-skills, cv-skill-group, cv-language
#import "layouts/book.typ": book, front-matter, main-matter, back-matter, epigraph
#import "layouts/slides.typ": slides, slide, title-slide, section-slide, two-col-slide, image-slide, quote-slide

// Components
#import "components/tables.typ": styled-table, kv-table, status-table, wide-table, compact-table, scell, header-cell
#import "components/figures.typ": fig, side-by-side, fig-grid, subfigure
#import "components/code.typ": code-block, icode
#import "components/callouts.typ": callout, note, warning, tip, important, caution
#import "components/layout.typ": two-column, margin-note, hrule

// Utils
#import "utils/colors.typ": accent-palette, status-color, status-colors
#import "utils/typography.typ": font-sans, font-serif, font-mono

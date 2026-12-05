// Design tokens: the greyscale, the stroke weights and the per-layout metrics.
//
// Everything visual that is NOT a brand hue lives here, so a fork that wants a
// different look edits this file instead of hunting literals through five
// layouts. utils/colors.typ is the other half — the brand palette and the
// accent derivation; the two are deliberately independent, because benou's
// chrome is monochrome and only the accent ever carries colour.
//
// Ink and ground are named for the job, not the value, so a restyle can move a
// token without its name going stale. The comment on each line is the actual
// list of call sites: if a token ends up used once, it is a candidate for
// folding into its neighbour.

// Text and stroke inks, darkest to lightest.
#let ink = (
  strong: black,      // headings, primary rules, inverted bands
  deep: luma(60),     // CV job title
  label: luma(70),    // callout labels
  body: luma(80),     // letterhead, signer title, CV organisation
  frame: luma(90),    // the `frame` callout tier's outline
  soft: luma(100),    // captions, metadata, margin notes, detail lines
  muted: luma(120),   // fine print, build stamps, page numbers
  dim: luma(140),     // slide footer stamp
  quiet: luma(160),   // line numbers, CV footer, list dashes, soft bars
  line: luma(180),    // table strokes, letter fold marks
  hair: luma(200),    // hairline separators, speaker-note top border
)

// Fills. Three tones is the whole range: the chrome is paper, one wash and one
// shade. (0.0.2 drifted to four — luma(240/242/245/248) — for no visible gain.)
#let ground = (
  page: white,
  tint: luma(245),    // code blocks, speaker notes, the `mark` callout
  shade: luma(240),   // table header rows, the `stop` callout ground
)

// Stroke weights. `base` is the house hairline: every page rule, table stroke
// and separator that has no reason to be louder uses it.
#let rule = (
  hair: 0.25pt,       // letter fold marks
  fine: 0.3pt,        // invoice footer and notes separators
  base: 0.5pt,        // page rules, table strokes, header/footer lines
  mark: 0.75pt,       // the `stop` callout outline
  bold: 1pt,          // title-page rules, CV and slide heading underlines
  bar: 2pt,           // the `aside` callout's left bar
  heavy: 2.5pt,       // the `frame` callout's left bar
  edge: 3pt,          // code block and highlight box left edge
)

// Per-layout page metrics and type scale. One entry per layout, read at the top
// of the layout as `#let st = styles.report`. A fork restyles by editing the
// numbers here; only a structural change needs to touch layouts/.
#let styles = (
  report: (
    margin: (left: 1in, right: 1in, top: 1in, bottom: 1in),
    body: 11pt,
    h1: 16pt,
    h2: 14pt,
    title: 20pt,        // doc-type and title on the title page
    notice: 14pt,       // the not-for-publication block
    disclaimer: 12pt,   // the DISCLAIMER heading; its body is `small`
    small: 9pt,
  ),
  slides: (
    width: 254mm,
    height: (("16-9"): 142.9mm, ("4-3"): 190.5mm),
    margin: (left: 1.5cm, right: 1.5cm, top: 1.8cm, bottom: 1.2cm),
    body: 18pt,
    title: 36pt,        // title slide
    section: 32pt,      // section divider
    quote: 24pt,
    subtitle: 22pt,     // title-slide subtitle
    slide-title: 22pt,  // content slide heading
    h3: 18pt,
    author: 16pt,
    caption: 14pt,      // image-slide caption, event line, date
    footer: 8pt,
    stamp: 7pt,
  ),
  letter: (
    margin: (left: 25mm, right: 20mm, top: 20mm, bottom: 25mm),
    body: 11pt,
    subject: 12pt,
    signer: 10pt,
    small: 9pt,         // reference and doc-ID lines
    label: 10pt,        // Enclosures / CC headings
    stamp: 6pt,
  ),
  cv: (
    margin: 1cm,
    body: 9pt,
    name: 20pt,
    h1: 11pt,
    h2: 9pt,
    title: 10pt,
    sub: 8.5pt,         // cv-sub-entry title
    small: 8pt,
    stamp: 6pt,
    photo: 2.5cm,
  ),
  invoice: (
    margin: (left: 25mm, right: 20mm, top: 20mm, bottom: 25mm),
    body: 10pt,
    title: 16pt,
    total: 12pt,
    meta: 9pt,
    small: 8pt,
    footer: 7pt,
  ),
)

// Component tour — everything the library ships besides the layouts
// themselves, demonstrated on top of the report layout.

#import "../lib.typ": *

#show: report.with(
  title: "Component Tour",
  author: "Benou",
  date: datetime.today(),
)

= Units & Quantities

The resistor has a value of #qty(4.7, "kOhm") with a tolerance of #qty(1, "%").
The measurement was #qty(12345.678, "m") at #qty(25, "degC").
Force: #qty(9.81, "kg m s^{-2}"). Pressure: #qty(101325, "Pa").
Speed of light: #qty(299792458, "m s^{-1}").

Slash notation: #unit("kg m s^{-2}", per: "slash").
Number formatting: #num(1234567.89) — digits grouped in threes either side of
the separator.

Very large and very small magnitudes are typeset as a power of ten rather than
run together: #num(1e-7), #num(1.5e21), #qty(6.022e23, "mol^{-1}").
A whole float loses the `.0` that only marked its type (#num(1500.0)); pass the
number as a string to keep trailing zeros exactly as written: #num("1500.0").

= Equations

Euler's identity:
$ e^(i pi) + 1 = 0 $ <eq:euler>

The Gaussian integral:
$ integral_(-infinity)^(infinity) e^(-x^2) dif x = sqrt(pi) $ <eq:gauss>

As shown in @eq:euler and @eq:gauss, display equations are automatically
numbered and cross-references work via labels.

= Tables

Key/value block — a dictionary, insertion order preserved:

#kv-table((
  "Instrument": [Mitutoyo CMM],
  "Part": [BN-001 Rev. 2],
  "Operator": [BB],
  "Conditions": [20 °C, 45 % RH],
))

Status cells inside a table — vocabulary: good/pass, warn, bad/fail:

#status-table(
  header: ([Test], [Result], [Status]),
  [Voltage], [3.31 V], scell([Pass], "good"),
  [Ripple], [48 mV], scell([Check], "warn"),
  [Current], [212 mA], scell([Fail], "bad"),
)

A wide table split into chunks, the row-name column repeated per chunk:

#split-table(
  "Char.",
  ("P1", "P2", "P3", "P4", "P5", "P6", "P7", "P8"),
  (
    ([0.70], [0.71], [0.69], [0.75], [0.70], [0.70], [0.72], [0.71]),
    ([1.20], [1.21], [1.19], [1.22], [1.20], [1.21], [1.20], [1.20]),
  ),
  ("Ø ext.", "Pitch"),
  status: (
    ("good", "good", "warn", "bad", "good", "good", "good", "good"),
    ("good", "good", "good", "good", "good", "good", "good", "good"),
  ),
  cols-per-table: 5,
  caption: [Per-part measurements, chunked at five columns.],
) <tab:meas>

Results are summarised in @tab:meas.

= Callouts

#note[Informational note — methodology, definitions, remarks.]

#tip[A helpful suggestion.]

#warning[Something to watch out for.]

#important[Critical information the reader must not miss.]

#note(title: [Definition])[Any callout takes an optional title.]

= Icons

Inline, in the current ink and at the current size: #icon("check") done,
#icon("pending") pending, #icon("cross") dropped. They scale with the text
they sit in — #text(size: 1.6em)[#icon("git") a heading-sized glyph] — and
take a fill: #icon("warning", fill: luma(120)).

As table keys — `kv-table` takes pairs when the key is content, not just a
plain dictionary:

#kv-table((
  ([#icon("person") Author], [Benou]),
  ([#icon("calendar") Date], [2026-07-25]),
  ([#icon("branch") Branch], [main]),
  ([#icon("legal") Status], [Draft]),
))

= Code Blocks

#code-block(
  lang: "python",
  line-numbers: true,
  highlight-lines: (5, 6),
  caption: [Z-score outlier removal.],
  ```python
  def clean(col, threshold=3.0):
      """Drop rows more than `threshold` standard deviations out."""
      z = (col - col.mean()) / col.std()
      mask = z.abs() < threshold
      removed = (~mask).sum()
      print(f"removed {removed} outliers out of {len(col)} samples")
      return col[mask]
  ```.text,
) <lst:clean>

Inline code like #icode[clean(df.temperature)] is boxed; @lst:clean is
referenceable through its caption.

#code-block(
  "SELECT sensor_id, avg(value) FROM readings GROUP BY sensor_id;",
  lang: "sql",
)

= Figures

Single captioned figure, referenceable as @fig:photo:

#fig(image("../assets/sample-photo.png"), caption: [Sample photo (PNG).], width: 60%) <fig:photo>

Side-by-side panels, unnumbered captions under each:

#side-by-side(
  image("../assets/sample-photo.png"),
  image("../assets/sample-chart.svg"),
  captions: ([Raster (PNG)], [Vector (SVG)]),
  caption: [Comparing raster and vector formats.],
)

Figure grid — ONE figure number, auto-lettered (a)/(b) panels; the labelled
cell is individually referenceable, so @fig:grid-photo renders "Figure N(a)":

#fig-grid(
  [#subfig(image("../assets/sample-photo.png"), caption: [Photo.]) <fig:grid-photo>],
  subfig(image("../assets/sample-chart.svg"), caption: [Chart.]),
  subfig(image("../assets/sample-diagram.pdf"), caption: [Diagram.]),
  subfig(image("../assets/sample-photo.jpg"), caption: [Photo again (JPEG).]),
  caption: [All Typst-supported image formats under one number.],
) <fig:grid>

The legacy named form with hand-written letters still works:

#fig-grid(
  figures: (image("../assets/sample-photo.png"), image("../assets/sample-chart.svg")),
  captions: ([Photo], [Chart]),
  caption: [Legacy grid form.],
)

_Note: Typst supports PNG, JPEG, SVG, and PDF images — not TIFF._

Line drawings want a fixed *stroke weight* across figures rather than a fixed
width, which is what `schematic` gives: it renders the image at a multiple of
its true natural size, so a 1px stroke lands at 0.75pt whatever canvas the
drawing was made on. (`scale()` cannot do this — see the note in
`components/figures.typ`.)

#fig(
  schematic(image("../assets/sample-chart.svg")),
  caption: [A 400 px canvas at the default factor 1: 300pt wide, 1px strokes at 0.75pt.],
) <fig:schematic>

= Layout Helpers

#margin-note[A note placed in the right page margin.]

#two-column[
  Text can temporarily flow across two columns. This paragraph fills the left
  column first and continues on the right, which is useful for compact
  side-by-side prose such as strengths and risks.

  A second paragraph keeps flowing through the same block.
]

#hrule(label: "Section Break")

Body text continues after the rule.

= Theme & Accent

Content a document defines itself can match the library's chrome instead of
guessing at it. The greyscale, the stroke weights and the per-layout metrics are
public as `theme`, and `get-accent()` reads whatever accent the layout was given:

#context block(
  width: 100%,
  inset: 10pt,
  fill: theme.ground.tint,
  stroke: (left: theme.rule.edge + get-accent()),
  {
    text(weight: "bold")[A box of the document's own making]
    linebreak()
    text(size: 0.9em, fill: theme.ink.soft)[
      Ground `theme.ground.tint`, edge `theme.rule.edge` in the layout's accent,
      secondary text `theme.ink.soft` — the same tokens the built-in callouts and
      code blocks use, so it sits in the page rather than on it.
    ]
  },
)

A fork restyles every layout by editing `utils/theme.typ` alone; the report's
own type scale, for instance, is `theme.styles.report`
(#repr(theme.styles.report.h1) / #repr(theme.styles.report.h2) /
#repr(theme.styles.report.body)).

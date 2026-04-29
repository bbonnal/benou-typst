#import "../lib.typ": *

// Register glossary entries
#glossary-entry("cpu", "CPU", "Central Processing Unit", description: [The main processor.])
#glossary-entry("gpu", "GPU", "Graphics Processing Unit", description: [Parallel computation chip.])
#glossary-entry("ram", "RAM", "Random Access Memory", description: [Volatile memory.])

#show: report.with(
  title: "New Helpers Demo",
  author: "Benou",
  date: datetime.today(),
  accent: rgb("#2C5AA0"),
)

#show: thm-rules

= Units & Quantities

The resistor has a value of #qty(4.7, "kOhm") with a tolerance of #qty(1, "%").
The measurement was #qty(12345.678, "m") at #qty(25, "degC").
Force: #qty(9.81, "kg m s^{-2}"). Pressure: #qty(101325, "Pa").
Speed of light: #qty(299792458, "m s^{-1}").

Slash notation: #unit("kg m s^{-2}", per: "slash").
Number formatting: #num(1234567.89).

= Badges & Pills

Status: #badge[Active] #badge(color: rgb("#1A7F37"))[Passed] #badge(color: rgb("#CF222E"))[Failed]

Tags: #pill[Typst] #pill[v0.0.2] #pill(color: rgb("#8250DF"))[Beta]

= Blockquotes

#blockquote(attribution: [Albert Einstein])[
  Imagination is more important than knowledge. Knowledge is limited. Imagination encircles the world.
]

= Checklists

#checklist(
  check[Write unit helpers],
  check[Write badge helpers],
  check[Write block helpers],
  check(done: false)[Write documentation],
  check(done: false)[Publish package],
)

= Progress Bars

#progress-bar(75, label: [75%])
#v(0.5em)
#progress-bar(30, label: [30%], accent: rgb("#1A7F37"))
#v(0.5em)
#progress-bar(100, label: [Done!])

= Timeline

#timeline((
  timeline-entry([2024-Q1], [Project kickoff], description: [Initial planning and requirements gathering.]),
  timeline-entry([2024-Q2], [v0.0.1 release], description: [Single-file report template.]),
  timeline-entry([2024-Q3], [v0.0.2 development], description: [Comprehensive rewrite with 8 layouts.]),
  timeline-entry([2025-Q1], [Helpers added], description: [Theorems, algorithms, units, glossary, badges, blocks.]),
))

= Theorems & Proofs

#definition(title: "Convergence")[
  A sequence $(a_n)$ converges to $L$ if for every $epsilon > 0$ there exists $N in NN$ such that $|a_n - L| < epsilon$ for all $n > N$.
]

#theorem(title: "Squeeze Theorem")[
  If $a_n <= b_n <= c_n$ for all $n$ and $lim a_n = lim c_n = L$, then $lim b_n = L$.
]

#proof[
  Let $epsilon > 0$. Since $a_n -> L$ and $c_n -> L$, there exist $N_1, N_2$ such that $|a_n - L| < epsilon$ for $n > N_1$ and $|c_n - L| < epsilon$ for $n > N_2$. Take $N = max(N_1, N_2)$. Then for $n > N$: $ L - epsilon < a_n <= b_n <= c_n < L + epsilon $ so $|b_n - L| < epsilon$.
]

#lemma[Every bounded monotone sequence converges.]

= Equations

Euler's identity:
$ e^(i pi) + 1 = 0 $ <eq:euler>

The Gaussian integral:
$ integral_(-infinity)^(infinity) e^(-x^2) dif x = sqrt(pi) $ <eq:gauss>

Maxwell's equations in differential form:
$ nabla dot bold(E) = rho / epsilon_0, quad nabla times bold(B) - mu_0 epsilon_0 (partial bold(E)) / (partial t) = mu_0 bold(J) $ <eq:maxwell>

As shown in @eq:euler and @eq:gauss, display equations are automatically numbered. Cross-references work via labels, as demonstrated with @eq:maxwell.

= Algorithm

#algorithm(caption: [Binary Search],
  algo-func("BinarySearch", [$A$, $"target"$], (
    [Let $"low" arrow.l 0$, $"high" arrow.l |A| - 1$],
    ..algo-while([$"low" lt.eq "high"$], (
      [Let $"mid" arrow.l floor(("low" + "high") / 2)$],
      ..algo-if([$A["mid"] = "target"$], (
        ..algo-return[$"mid"$],
      ), else-body: (
        ..algo-if([$A["mid"] < "target"$], (
          [$"low" arrow.l "mid" + 1$],
        ), else-body: (
          [$"high" arrow.l "mid" - 1$],
        )),
      )),
    )),
    ..algo-return[$-1$ #algo-comment[not found]],
  )),
)

= Code Blocks

== Python — data processing with Pandas

#code-block(
  lang: "python",
  line-numbers: true,
  highlight-lines: (8, 9, 10),
  caption: [Sensor data pipeline with outlier removal.],
  ```python
import numpy as np
import pandas as pd
from pathlib import Path
from dataclasses import dataclass

@dataclass
class SensorConfig:
    name: str
    unit: str
    threshold: float = 3.0  # z-score threshold for outlier removal
    sampling_rate_hz: float = 1000.0

def load_and_clean(path: Path, config: SensorConfig) -> pd.DataFrame:
    """Load a CSV, drop NaN rows, and remove outliers via z-score."""
    df = pd.read_csv(path, parse_dates=["timestamp"])
    df = df.dropna(subset=[config.name])

    # Z-score outlier removal
    col = df[config.name]
    z = (col - col.mean()) / col.std()
    mask = z.abs() < config.threshold
    removed = (~mask).sum()
    df = df.loc[mask].reset_index(drop=True)
    print(f"[{config.name}] removed {removed} outliers out of {len(col)} samples")

    # Resample to uniform grid
    df = df.set_index("timestamp").resample(
        f"{1 / config.sampling_rate_hz:.6f}s"
    ).interpolate(method="linear")

    return df

if __name__ == "__main__":
    cfg = SensorConfig(name="temperature", unit="°C", threshold=2.5)
    result = load_and_clean(Path("data/sensor_log.csv"), cfg)
    print(result.describe())
  ```.text,
)

== C\# — async REST API controller

#code-block(
  lang: "csharp",
  line-numbers: true,
  highlight-lines: (18, 19, 20, 21),
  caption: [ASP.NET Core controller with repository pattern and validation.],
  ```csharp
using Microsoft.AspNetCore.Mvc;
using System.ComponentModel.DataAnnotations;

namespace Sensors.Api.Controllers;

public record SensorReading(
    [Required] string SensorId,
    [Range(-40, 125)] double Temperature,
    DateTime? Timestamp = null
);

public record SensorStats(string SensorId, double Mean, double StdDev, int Count);

[ApiController]
[Route("api/[controller]")]
public class SensorsController : ControllerBase
{
    private readonly ISensorRepository _repo;
    private readonly ILogger<SensorsController> _logger;

    public SensorsController(ISensorRepository repo, ILogger<SensorsController> logger)
    {
        _repo = repo;
        _logger = logger;
    }

    /// <summary>POST a batch of readings for a given sensor.</summary>
    [HttpPost("{sensorId}/readings")]
    [ProducesResponseType(StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> PostReadings(
        string sensorId,
        [FromBody] IReadOnlyList<SensorReading> readings,
        CancellationToken ct)
    {
        if (readings.Count == 0)
            return BadRequest("At least one reading is required.");

        var stamped = readings.Select(r => r with
        {
            SensorId = sensorId,
            Timestamp = r.Timestamp ?? DateTime.UtcNow,
        }).ToList();

        await _repo.InsertBatchAsync(stamped, ct);
        _logger.LogInformation("Stored {Count} readings for {Id}", stamped.Count, sensorId);

        return CreatedAtAction(nameof(GetStats), new { sensorId }, null);
    }

    /// <summary>GET aggregated stats for a sensor.</summary>
    [HttpGet("{sensorId}/stats")]
    public async Task<ActionResult<SensorStats>> GetStats(
        string sensorId,
        [FromQuery] DateTime? since,
        CancellationToken ct)
    {
        var stats = await _repo.GetStatsAsync(sensorId, since, ct);
        if (stats is null)
            return NotFound();

        return Ok(stats);
    }
}
  ```.text,
)

== Side-by-side comparison — minimal style

#code-block(
  lang: "python",
  caption: [Simple code block without line numbers.],
  "def greet(name: str) -> str:\n    return f\"Hello, {name}!\"\n\nfor user in [\"Alice\", \"Bob\"]:\n    print(greet(user))",
)

= Images

Single image with caption (PNG):
#fig(image("../assets/sample-photo.png"), caption: [Sample photo in PNG format.], width: 70%)

JPEG variant:
#fig(image("../assets/sample-photo.jpg"), caption: [Same image in JPEG format.], width: 70%)

Vector chart (SVG):
#fig(image("../assets/sample-chart.svg"), caption: [Bar chart in SVG format.], width: 50%)

PDF diagram:
#fig(image("../assets/sample-diagram.pdf"), caption: [Block diagram in PDF format.], width: 50%)

Side-by-side comparison of raster vs. vector:
#side-by-side(
  image("../assets/sample-photo.png"),
  image("../assets/sample-chart.svg"),
  captions: ([Raster (PNG)], [Vector (SVG)]),
  caption: [Comparing raster and vector formats.],
)

Grid of all four supported formats:
#fig-grid(
  figures: (
    image("../assets/sample-photo.png"),
    image("../assets/sample-photo.jpg"),
    image("../assets/sample-chart.svg"),
    image("../assets/sample-diagram.pdf"),
  ),
  captions: ([PNG], [JPEG], [SVG], [PDF]),
  columns: 2,
  caption: [All four Typst-supported image formats.],
)

_Note: Typst does *not* support TIFF. Use PNG or JPEG for raster, SVG or PDF for vector._

= Glossary Demo

The #gls("cpu") is the main processor. The #gls("gpu") handles graphics. The system needs enough #gls("ram") to run.

Later references: #gls("cpu"), #gls("gpu"), #gls("ram").

#print-glossary()

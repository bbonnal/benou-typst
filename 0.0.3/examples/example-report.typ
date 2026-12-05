#import "../lib.typ": report, styled-table, status-table, compact-table, scell, note, warning, code-block, icode, two-column, hrule

#show: report.with(
  title: "Quarterly Performance Analysis",
  doc-type: "Technical Report",
  author: "Benjamin Bonnal",
  // A real document does not spell these out: `benou new` freezes them in a
  // .benou-id next to the source and the layout reads the whole record with
  // `id: toml(".benou-id")`. The examples are loose files with no directory of
  // their own, so they use the older field-by-field form — still supported, but
  // a value here that contradicted a frozen one would stop the build.
  code: "BENOU",
  uid: "K7X2QF",       // unique per document; `benou new` generates this
  revision: 2,
  draft: true,
  toc: true,
  illustration: image("../assets/sample-photo.png", width: 60%),
  introduction: [
    This report presents the quarterly performance analysis for Q1 2026. It covers key metrics across all production systems, identifies emerging trends, and provides actionable recommendations for the engineering team.

    The analysis follows the standard Benou evaluation framework applied to telemetry data collected over a 90-day period from all 12 production nodes, comprising approximately 15.5 million data points.
  ],
  revision-history: (
    (rev: "0.1", date: "2026-01-10", author: "BB", description: "Initial draft"),
    (rev: "1.0", date: "2026-02-15", author: "BB", description: "First release after internal review"),
    (rev: "2.0", date: "2026-03-28", author: "BB", description: "Updated with Q1 2026 data"),
  ),
)

= Methodology

Our analysis follows the standard Benou evaluation framework. Data was collected from all production systems over a 90-day period and aggregated using standard statistical methods.

== Data Collection

Telemetry data was collected at 1-minute intervals from all 12 production nodes. The dataset comprises approximately 15.5 million data points.

== Statistical Methods

We applied standard descriptive statistics (mean, median, standard deviation) along with trend analysis using linear regression.

= Results

#styled-table(
  columns: (1fr, auto, auto, auto),
  header: ([Metric], [Q4 2025], [Q1 2026], [Change]),
  [Uptime], [99.92%], [99.97%], [+0.05%],
  [Avg Response Time], [142ms], [128ms], [-9.9%],
  [Error Rate], [0.08%], [0.05%], [-37.5%],
  [Throughput], [1,240 req/s], [1,380 req/s], [+11.3%],
)

#note[All metrics show improvement compared to the previous quarter. The response time reduction is attributed to the caching layer deployed in January.]

== System Health

#status-table(
  header: ([Node], [CPU], [Memory], [Disk], [Status]),
  [prod-01], scell[OK], scell[OK], scell[OK], scell([Pass], status: "pass"),
  [prod-02], scell[OK], scell([High], status: "warn"), scell[OK], scell([Warning], status: "warn"),
  [prod-03], scell[OK], scell[OK], scell([Full], status: "fail"), scell([Fail], status: "fail"),
)

== Detailed Breakdown

#compact-table(
  header: ([Day], [Req/s], [p50], [p95], [p99], [Errors]),
  [Mon], [1380], [45ms], [128ms], [312ms], [12],
  [Tue], [1420], [42ms], [122ms], [298ms], [8],
  [Wed], [1350], [48ms], [135ms], [340ms], [15],
  [Thu], [1410], [43ms], [125ms], [305ms], [9],
  [Fri], [1290], [51ms], [140ms], [360ms], [18],
)

#hrule(label: "Analysis")

#two-column[
  *Strengths:* The #icode[caching-layer-v2] deployment resulted in a consistent p50 latency reduction. Connection pooling changes in #icode[db-proxy] further reduced tail latencies.

  *Risks:* Node prod-03 disk usage crossed the 90% threshold. Storage expansion is scheduled for May.
]

#code-block(
  "thresholds:\n  cpu_percent: 85\n  memory_percent: 90\n  disk_percent: 90\n  error_rate: 0.1\n  response_p99_ms: 500",
  lang: "yaml",
  caption: [Alert threshold configuration],
  line-numbers: true,
)

#warning[Node prod-03 disk usage has triggered the 90% threshold. Immediate action required.]

= Conclusion

Performance metrics show consistent improvement across all key indicators. We recommend continuing the current optimization strategy.

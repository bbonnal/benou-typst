#import "../lib.typ": report, styled-table, note

#show: report.with(
  title: "Quarterly Performance Analysis",
  doc-type: "Technical Report",
  author: "Benjamin Bonnal",
  code: "BENOU",
  sequence: 1,
  revision: 1,
  draft: true,
)

= Introduction

This report presents the quarterly performance analysis for Q1 2026. It covers key metrics, identifies trends, and provides actionable recommendations for the next quarter.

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

= Conclusion

Performance metrics show consistent improvement across all key indicators. We recommend continuing the current optimization strategy.

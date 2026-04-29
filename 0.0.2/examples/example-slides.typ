#import "../lib.typ": slides, slide, two-col-slide, quote-slide, grid-slide, highlight-box, image-slide, section-slide, speaker-note, styled-table, note

#show: slides.with(
  title: "Precision Temperature Measurement",
  subtitle: "From Sensors to Calibration",
  author: "Benjamin Bonnal — Benou SA",
  date: datetime(year: 2026, month: 4, day: 28),
  event: "Swiss Metrology Conference 2026",
  accent: rgb("#2C5AA0"),
)

= Introduction

== Why Temperature Matters

- Most frequently measured physical quantity in industry
- Critical for process control, quality assurance, and safety
- Measurement uncertainty directly impacts product quality
- Regulatory requirements (FDA, ISO, GMP) mandate traceability

== The Challenge

- Sensor drift over time
- Environmental influences on measurement
- Self-heating effects
- Thermal gradients and non-equilibrium conditions

= Sensor Technologies

== Platinum Resistance Thermometers

- Gold standard for precision: ±0.01°C achievable
- Wide range: -200°C to +660°C
- Excellent long-term stability
- Standardized (IEC 60751)

*Key equation:*

$ R(T) = R_0 (1 + alpha T) $

== Thermocouples vs. PRTs

#styled-table(
  columns: (auto, 1fr, 1fr),
  header: ([Property], [PRT], [Thermocouple]),
  [Accuracy], [±0.01°C], [±1°C],
  [Range], [-200 to 660°C], [-200 to 1800°C],
  [Response], [Slow (seconds)], [Fast (ms)],
  [Cost], [Medium--High], [Low],
)

= Calibration

== Calibration Process

+ Select reference standard (traceable to SI)
+ Define temperature points spanning range of use
+ Stabilize at each point (wait 10+ time constants)
+ Record readings and compute corrections
+ Calculate measurement uncertainty

#quote-slide(
  [Measurement without uncertainty is just a number.],
  attribution: [ISO/IEC Guide 98-3 (GUM)],
)

== Uncertainty Budget

#grid-slide(title: "Error Sources at a Glance", columns: 2,
  [
    *Type A (Statistical)*
    - Repeatability
    - Reproducibility
    - Short-term drift
  ],
  [
    *Type B (Systematic)*
    - Reference standard uncertainty
    - Environmental effects
    - Self-heating correction
  ],
  [
    #highlight-box(title: "Key Insight")[
      Type B contributions dominate in most industrial temperature measurements.
    ]
  ],
  [
    #note[GUM recommends combining both types as standard uncertainties before computing the expanded uncertainty.]
  ],
)

#two-col-slide(title: "Lab vs. Field Calibration",
  [
    *Laboratory*
    - Controlled environment
    - Lower uncertainty
    - Higher cost
    - Equipment must be shipped
  ],
  [
    *On-site*
    - Real operating conditions
    - Higher uncertainty
    - Lower downtime
    - Immediate feedback
  ],
)

#speaker-note[Mention that on-site calibration is growing at 15% annually due to Industry 4.0 requirements.]

== Key Takeaways

- Always state measurement uncertainty
- Calibrate at the conditions of use
- Recalibrate at defined intervals
- Document everything

#highlight-box(title: "Remember")[
  A measurement result without uncertainty is incomplete.
]

*Thank you!*

Contact: benjamin.bonnal\@petitpierre.ch

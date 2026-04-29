#import "../lib.typ": book, epigraph, styled-table, note, code-block, margin-note, hrule, kv-table

#show: book.with(
  title: "Practical Metrology",
  subtitle: "A Guide to Precision Measurement in Industry",
  author: "Benjamin Bonnal",
  publisher: "Benou Press",
  edition: "First Edition",
  dedication: [To everyone who measures twice.],
  toc: true,
  toc-depth: 2,
)

= Foundations of Measurement

#epigraph(
  [When you can measure what you are speaking about, and express it in numbers, you know something about it.],
  attribution: [Lord Kelvin, 1883],
)

Measurement is the foundation of engineering. Every manufactured part, every controlled process, and every scientific discovery relies on our ability to quantify physical phenomena with known uncertainty.

This chapter introduces the fundamental concepts of metrology: the science of measurement.

== The International System of Units

The SI system defines seven base units from which all other units are derived. Since the 2019 revision, all base units are defined in terms of fixed numerical values of fundamental physical constants.

The seven base units are:

+ Metre (m) -- length
+ Kilogram (kg) -- mass
+ Second (s) -- time
+ Ampere (A) -- electric current
+ Kelvin (K) -- temperature
+ Mole (mol) -- amount of substance
+ Candela (cd) -- luminous intensity

== Measurement Uncertainty

No measurement is complete without a statement of uncertainty. The Guide to the Expression of Uncertainty in Measurement (GUM) provides the internationally accepted framework for evaluating and expressing measurement uncertainty.

The combined standard uncertainty is computed as:

$ u_c = sqrt(sum_(i=1)^N (partial f) / (partial x_i) dot u(x_i))^2 $

where $u(x_i)$ is the standard uncertainty of each input quantity.

= Temperature Measurement

#epigraph(
  [Temperature is the most frequently measured physical quantity --- and perhaps the least understood.],
  attribution: [T.J. Quinn],
)

Temperature measurement is ubiquitous in industry, from process control to quality assurance. This chapter covers the principal sensor technologies and their metrological characteristics.

== Resistance Thermometry

Platinum resistance thermometers (PRTs) are the gold standard for precision temperature measurement. The relationship between resistance and temperature follows the Callendar-Van Dusen equation:

$ R(T) = R_0 (1 + A T + B T^2 + C(T - 100) T^3) $

where $R_0$ is the resistance at 0°C (typically 100 Ohm for a Pt100).

#styled-table(
  columns: (1fr, auto, auto, auto),
  header: ([Sensor Type], [Range], [Accuracy (typ)], [Response Time]),
  [Pt100 (Class A)], [-200 to 650°C], [±0.15°C at 0°C], [1--10 s],
  [Thermocouple (K)], [-200 to 1260°C], [±1.5°C], [0.1--1 s],
  [Thermistor (NTC)], [-40 to 150°C], [±0.1°C], [0.5--5 s],
  [IR Pyrometer], [-50 to 3000°C], [±1% of reading], [< 1 ms],
  caption: [Comparison of common temperature sensor technologies.],
)

== Calibration Procedures

Calibration establishes the relationship between sensor readings and true temperature values.#margin-note[See ISO/IEC 17025 for laboratory accreditation requirements.] A calibration typically involves comparison against a reference standard at multiple temperature points spanning the range of use.

#note[
  Always allow sufficient thermal stabilization time at each calibration point. A common rule of thumb is to wait at least 10 time constants after reaching the setpoint before recording data.
]

#kv-table(
  data: (
    "Calibration interval": "12 months",
    "Reference standard": "SPRT traceable to ITS-90",
    "Number of points": "5 minimum",
    "Stabilization criterion": "< 0.01 degrees C/min drift",
  ),
  caption: [Recommended calibration parameters for Pt100 sensors.],
)

= Dimensional Measurement

Dimensional metrology encompasses the measurement of length, angle, and geometric form. Modern coordinate measuring machines (CMMs) combine multiple measurement principles to characterize complex geometries.

== Coordinate Measuring Machines

A CMM typically provides measurement uncertainties in the range of 1--5 µm for lengths up to 1 metre. The maximum permissible error (MPE) is specified as:

$ "MPE" = A + L / K $

where $A$ is a constant (in µm), $L$ is the measured length, and $K$ is a divisor.

== Surface Roughness

Surface texture is characterized by parameters defined in ISO 4287. The most common parameter, $R_a$ (arithmetic mean roughness), is defined as:

$ R_a = 1/l integral_0^l |z(x)| d x $

where $l$ is the evaluation length and $z(x)$ is the profile height at position $x$.

#hrule(label: "Summary", accent: luma(120))

This chapter introduced the foundational principles of dimensional metrology. The next chapter will cover electrical measurement techniques.

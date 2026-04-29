#import "../lib.typ": datasheet, elec-table, abs-max-table, kv-table, note

#show: datasheet.with(
  title: "BN-TEMP-200",
  subtitle: "High-Precision Digital Temperature Sensor",
  part-number: "BN-TEMP-200A",
  part-revision: "2.1",
  status: "Production",
  key-specs: (
    (label: "Accuracy", value: "±0.1°C (typ)"),
    (label: "Resolution", value: "16-bit"),
    (label: "Range", value: "-40°C to +125°C"),
    (label: "Interface", value: "I²C / SPI"),
    (label: "Supply Voltage", value: "1.7V to 3.6V"),
    (label: "Supply Current", value: "3.5 µA (typ)"),
    (label: "Package", value: "DFN-6 (2x2mm)"),
  ),
  features: (
    [±0.1°C accuracy from -20°C to +80°C],
    [Ultra-low power: 3.5 µA active, 0.1 µA shutdown],
    [Factory calibrated — no user calibration needed],
    [Programmable alert thresholds with interrupt output],
    [I²C fast-mode (400 kHz) and SPI (10 MHz)],
    [Automotive AEC-Q100 Grade 1 qualified],
  ),
  applications: (
    [Industrial process control],
    [HVAC systems],
    [Battery thermal management],
    [Medical devices],
    [Environmental monitoring],
  ),
)

= Description

The BN-TEMP-200 is a high-precision digital temperature sensor designed for applications requiring accurate and reliable temperature measurement. The device features factory-calibrated digital output via I²C or SPI interface, eliminating the need for external calibration or signal conditioning circuitry.

The sensor integrates a band-gap temperature sensing element, a 16-bit sigma-delta ADC, and digital processing in a compact DFN-6 package. An on-chip voltage reference and oscillator minimize external component requirements.

= Absolute Maximum Ratings

#abs-max-table(
  (
    ([Supply Voltage (VDD)], [$V_"DD"$], [-0.3 to +4.0], [V]),
    ([I/O Voltage], [$V_"IO"$], [-0.3 to VDD+0.3], [V]),
    ([Storage Temperature], [$T_"stg"$], [-65 to +150], [°C]),
    ([ESD (HBM)], [], [±4000], [V]),
  ),
)

#note[Stresses beyond absolute maximum ratings may cause permanent damage. Exposure to maximum rating conditions for extended periods may affect device reliability.]

= Electrical Characteristics

Conditions: $V_"DD"$ = 3.3V, $T_A$ = 25°C unless otherwise noted.

#elec-table(
  (
    ([Supply Voltage], [$V_"DD"$], [1.7], [3.3], [3.6], [V]),
    ([Supply Current (active)], [$I_"DD"$], [--], [3.5], [7.0], [µA]),
    ([Supply Current (shutdown)], [$I_"SD"$], [--], [0.1], [0.5], [µA]),
    ([Temperature Accuracy (-20 to 80°C)], [$epsilon$], [--], [±0.1], [±0.25], [°C]),
    ([Temperature Accuracy (full range)], [$epsilon$], [--], [±0.3], [±0.5], [°C]),
    ([Resolution], [], [--], [16], [--], [bits]),
    ([Conversion Time (16-bit)], [$t_"conv"$], [--], [15.5], [20], [ms]),
    ([I²C Clock Frequency], [$f_"SCL"$], [0], [--], [400], [kHz]),
    ([SPI Clock Frequency], [$f_"SCLK"$], [0], [--], [10], [MHz]),
  ),
)

= Register Map

#kv-table(
  data: (
    ("0x00", "Temperature MSB (read-only)"),
    ("0x01", "Temperature LSB (read-only)"),
    ("0x02", "Configuration register"),
    ("0x03", "Alert high threshold MSB"),
    ("0x04", "Alert high threshold LSB"),
    ("0x05", "Alert low threshold MSB"),
    ("0x06", "Alert low threshold LSB"),
    ("0x07", "Device ID (read-only, value: 0xA2)"),
  ),
  key-width: 15%,
)

= Ordering Information

#kv-table(
  data: (
    ("BN-TEMP-200A", "DFN-6, I²C/SPI, -40°C to +125°C"),
    ("BN-TEMP-200A-TR", "Tape & reel, 3000 units"),
    ("BN-TEMP-200A-EVK", "Evaluation kit with USB interface board"),
  ),
)

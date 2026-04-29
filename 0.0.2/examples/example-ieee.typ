#import "../lib.typ": ieee, styled-table

#show: ieee.with(
  title: "Low-Power Sensor Fusion Architecture for Industrial IoT Edge Devices",
  authors: (
    (name: "B. Bonnal", affiliation: 1),
    (name: "C. Martin", affiliation: 2),
  ),
  affiliations: (
    "Benou SA, Lausanne, Switzerland",
    "ETH Zürich, Zürich, Switzerland",
  ),
  abstract: [
    This paper presents a low-power sensor fusion architecture optimized for industrial IoT edge devices. The proposed architecture integrates inertial, thermal, and vibration sensor data using a lightweight neural network running on a Cortex-M4 microcontroller. We achieve real-time classification of machine health states at 3.2 mW average power consumption, representing a 5x improvement over comparable approaches. Field trials on rotating machinery demonstrate 96.7% accuracy for predictive maintenance applications.
  ],
  keywords: ("sensor fusion", "edge computing", "industrial IoT", "predictive maintenance", "low-power design"),
  journal: "IEEE Transactions on Industrial Electronics",
  accent: rgb("#003366"),
)

= Introduction

The proliferation of industrial IoT (IIoT) sensors has created an unprecedented opportunity for predictive maintenance. However, transmitting raw sensor data to cloud infrastructure incurs significant energy, bandwidth, and latency costs. Edge processing addresses these challenges but is constrained by the limited computational and power budgets of embedded devices.

We propose a sensor fusion architecture that performs multi-modal classification entirely on-device, eliminating the need for cloud connectivity in normal operation.

= System Architecture

The architecture consists of three main components: a multi-channel analog front-end, a feature extraction pipeline, and a compact neural network classifier.

== Analog Front-End

The front-end simultaneously samples three sensor channels at different rates: accelerometer at 1.6 kHz, temperature at 10 Hz, and vibration (piezoelectric) at 3.2 kHz. A shared 12-bit SAR ADC with time-division multiplexing reduces silicon area.

== Feature Extraction

We extract 24 features per inference window:
- 8 statistical features from accelerometer (mean, variance, kurtosis, etc.)
- 4 temperature trend features (slope, curvature, deviation from baseline)
- 12 spectral features from vibration (FFT bin energies in 6 bands, peak frequency, spectral entropy)

== Neural Network Classifier

The classifier is a 3-layer fully-connected network (24-16-8-4) with ReLU activations, totaling 616 parameters (2.4 KB in INT8 quantization).

= Experimental Results

#styled-table(
  columns: (auto, auto, auto, auto),
  header: ([Health State], [Precision], [Recall], [F1]),
  [Normal], [0.98], [0.99], [0.985],
  [Bearing Wear], [0.95], [0.94], [0.945],
  [Misalignment], [0.97], [0.96], [0.965],
  [Imbalance], [0.96], [0.97], [0.965],
)

The system achieves 96.7% overall accuracy with balanced performance across all four health states. Average inference latency is 1.8 ms per window on the Cortex-M4 at 64 MHz.

== Power Analysis

Average power consumption during continuous monitoring is 3.2 mW, with the ADC and MCU contributing 1.4 mW and 1.8 mW respectively. This enables operation from a small lithium cell for over 18 months.

= Conclusion

We have demonstrated a practical sensor fusion architecture for industrial predictive maintenance that operates within the power and compute constraints of modern MCU-based edge devices. The architecture is generalizable to other multi-modal classification tasks in resource-constrained environments.

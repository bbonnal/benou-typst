#import "../lib.typ": ieee, styled-table, note, tip, code-block

#show: ieee.with(
  title: "Precision Calibration of Multi-Axis Force Sensors Using Machine Learning-Assisted Cross-Talk Compensation",
  authors: (
    (name: "B. Bonnal", affiliation: 1),
    (name: "L. Fischer", affiliation: 2),
    (name: "M. Kowalski", affiliation: 1),
  ),
  affiliations: (
    "Benou SA, Lausanne, Switzerland",
    "PTB – Physikalisch-Technische Bundesanstalt, Braunschweig, Germany",
  ),
  abstract: [
    Multi-axis force sensors suffer from inherent cross-talk between measurement channels, limiting achievable accuracy in precision applications. Traditional compensation relies on linear decoupling matrices determined at a single load level, leaving residual nonlinear errors on the order of 0.3--0.5% of full scale. We propose a machine learning-assisted calibration framework that models axis interactions as a nonlinear mapping and show that a compact neural network (3 hidden layers, 128 parameters total) reduces residual cross-talk to below 0.02% FS across the entire operating range. We validate the approach on a six-component force/torque sensor traceable to SI through a deadweight primary standard and demonstrate long-term stability over 12~months of industrial use.
  ],
  keywords: ("force sensor", "calibration", "cross-talk compensation", "neural network", "metrology", "traceability"),
  journal: "IEEE Transactions on Instrumentation and Measurement",
  accent: rgb("#003366"),
)

= Introduction

Multi-axis force and torque sensors are indispensable in robotics, biomechanics, aerospace testing, and advanced manufacturing. A six-component sensor simultaneously measures three force components ($F_x$, $F_y$, $F_z$) and three torque components ($M_x$, $M_y$, $M_z$). Due to mechanical coupling within the elastic element, loading along one axis produces parasitic signals on the other five. This phenomenon --- known as cross-talk --- is the dominant source of measurement uncertainty in precision applications.

The conventional approach involves determining a $6 times 6$ decoupling matrix $bold(C)$ from a set of calibration loads applied along each axis individually:

$ bold(F) = bold(C) dot bold(V) $

where $bold(V)$ is the raw voltage vector and $bold(F)$ the compensated force/torque vector. While effective for small loads, this linear model breaks down at higher load fractions due to material nonlinearity, geometric effects, and hysteresis.

We propose replacing the linear decoupling matrix with a compact neural network that captures the full nonlinear relationship between raw signals and true applied loads. The key contributions of this work are:

+ A calibration protocol compatible with existing deadweight standards that generates sufficient training data for the nonlinear model.
+ A neural network architecture small enough to run on embedded 32-bit microcontrollers at 10~kHz update rates.
+ A rigorous uncertainty analysis following the GUM framework, including model uncertainty contributions.
+ A 12-month stability study under industrial conditions.

= Related Work

== Linear Decoupling Methods

The ISO~376 and ASTM~E74 standards define calibration procedures for uniaxial force sensors. For multi-axis sensors, the decoupling matrix approach has been refined by several groups. Watson and Dally introduced the concept of interference-free calibration sequences. Park _et al._ extended this to higher-order polynomial corrections, achieving cross-talk below 0.1% FS for three-axis sensors.

== Machine Learning in Metrology

Neural networks for sensor calibration were explored as early as the 1990s. Pham and Liu applied a multilayer perceptron to compensate temperature drift in pressure sensors. More recently, Yao _et al._ used deep learning for six-axis force sensor decoupling but required over 10#super[4] parameters, making real-time embedded deployment impractical.

== Gap Analysis

No prior work combines (a) a compact, deployment-ready model with (b) GUM-compliant uncertainty budgets and (c) long-term stability validation. Our framework addresses all three.

= Sensor and Calibration Setup

== Sensor Design

The sensor under test is a monolithic strain-gauge-based six-component transducer with a rated capacity of 500~N / 50~N·m per axis. The elastic element is machined from 17-4~PH stainless steel with four instrumented flexure beams, each carrying two full Wheatstone bridges (one for force, one for moment). The nominal sensitivity is 1.2~mV/V at full load.

#styled-table(
  columns: (auto, auto, auto),
  header: ([Parameter], [Value], [Unit]),
  [Rated force capacity], [500], [N],
  [Rated torque capacity], [50], [N·m],
  [Combined nonlinearity (each axis)], [< 0.05], [% FS],
  [Cross-talk (linear decoupled)], [< 0.3], [% FS],
  [Operating temperature range], [$-10$ to $+60$], [°C],
  [Bridge excitation], [5.0], [V],
  [Output noise (1~kHz BW)], [< 2], [$mu$V],
)

== Calibration Apparatus

Calibration loads are generated by a deadweight machine traceable to the Swiss Federal Institute of Metrology (METAS) through stainless steel mass standards with relative uncertainty $u_"rel" = 5 times 10^(-6)$. The loading fixture allows applying forces along each axis independently and at 15° increments in combined-load configurations.

For each axis, we apply 11 ascending and 11 descending load steps (0%, 10%, ..., 100% FS), repeated three times for averaging. Combined-load sequences add 72 off-axis conditions (6 axis pairs $times$ 12 angular positions), bringing the total calibration dataset to 414 unique load conditions.

== Data Acquisition

Signals are digitized by a 24-bit simultaneous-sampling ADC (LTC2378-24) at 10~kSa/s per channel, with anti-aliasing filters at 4~kHz. Each measurement point averages 10#super[4] samples (1~s integration). Temperature is monitored continuously with a Pt100 RTD embedded in the elastic element.

= Method

== Linear Baseline

The decoupling matrix is computed by least-squares regression on the single-axis calibration data:

$ bold(C) = bold(F)_"ref" bold(V)^top (bold(V) bold(V)^top)^(-1) $

This provides the baseline against which we benchmark the neural network. Residual errors after linear decoupling are dominated by:

- Cross-axis nonlinearity at high loads ($> 60%$ FS)
- Hysteresis-induced asymmetry between loading and unloading
- Temperature sensitivity of the bridge offset

== Neural Network Architecture

We model the decoupling as a function $hat(bold(F)) = f_theta (bold(V), T)$ where $T$ is the sensor temperature. The architecture is deliberately compact:

#styled-table(
  columns: (auto, auto, auto),
  header: ([Layer], [Size], [Activation]),
  [Input], [7 (6 voltages + temperature)], [---],
  [Hidden 1], [16], [ReLU],
  [Hidden 2], [12], [ReLU],
  [Hidden 3], [8], [ReLU],
  [Output], [6 ($F_x, F_y, F_z, M_x, M_y, M_z$)], [Linear],
)

The total parameter count is 438, fitting comfortably in the 2~KB SRAM budget of a Cortex-M0+ microcontroller. We use batch normalization on the input layer only, to handle the different scale of voltage and temperature inputs.

== Training Procedure

The dataset (414 load conditions $times$ 3 repetitions = 1242 samples) is split 80/10/10 into training, validation, and test sets. We train for 500 epochs using the Adam optimizer with an initial learning rate of $10^(-3)$ and cosine annealing. The loss function is the mean squared error in force/torque units:

$ cal(L) = 1 / (6N) sum_(i=1)^N sum_(j=1)^6 (hat(F)_(i,j) - F_("ref",i,j))^2 $

Early stopping on the validation set prevents overfitting. Training completes in under 30~seconds on a laptop CPU.

== Uncertainty Propagation

Following the GUM (Guide to the Expression of Uncertainty in Measurement), we identify three uncertainty contributions:

+ *Reference uncertainty* $u_"ref"$: from the deadweight standards, negligible ($< 0.001%$ FS).
+ *Repeatability* $u_"rep"$: standard deviation of repeated measurements, typically 0.005--0.01% FS.
+ *Model uncertainty* $u_"model"$: estimated by Monte Carlo dropout (50 forward passes with 10% dropout at inference). This captures the neural network's epistemic uncertainty.

The combined standard uncertainty for each output channel is:

$ u_c = sqrt(u_"ref"^2 + u_"rep"^2 + u_"model"^2) $

= Experimental Results

== Cross-Talk Reduction

The primary metric is the maximum cross-talk error observed across all 414 calibration conditions.

#styled-table(
  columns: (1fr, auto, auto, auto),
  header: ([Channel], [Linear (% FS)], [NN (% FS)], [Improvement]),
  [$F_x$], [0.31], [0.018], [17$times$],
  [$F_y$], [0.28], [0.015], [19$times$],
  [$F_z$], [0.45], [0.021], [21$times$],
  [$M_x$], [0.38], [0.019], [20$times$],
  [$M_y$], [0.33], [0.016], [21$times$],
  [$M_z$], [0.22], [0.012], [18$times$],
)

The neural network reduces worst-case cross-talk by approximately 20$times$ across all channels. The improvement is most pronounced for $F_z$ and $M_y$, which exhibit the strongest nonlinear coupling in this sensor geometry.

== Generalization to Combined Loads

A critical test is performance under combined loading, where two or more axes are loaded simultaneously. The test set includes 42 combined-load conditions not seen during training.

For the linear model, combined-load errors reach 0.52% FS due to interaction terms not captured by the matrix. The neural network maintains errors below 0.025% FS even under worst-case combined loading, confirming that it has learned the underlying physics rather than memorizing the calibration points.

== Temperature Sensitivity

We repeated the full calibration protocol at five temperatures: $-5$°C, 10°C, 23°C (reference), 40°C, and 55°C. The linear model's cross-talk degrades to 0.6% FS at the temperature extremes. The neural network, which receives temperature as an explicit input, maintains performance below 0.03% FS across the full range.

== Embedded Deployment

The trained model was exported to C using fixed-point Q15 arithmetic and deployed on an STM32L072 (Cortex-M0+, 32~MHz, 20~KB SRAM). Inference time per sample is 42~$mu$s, well within the 100~$mu$s budget for 10~kHz operation. Memory footprint is 1.8~KB for weights and 0.4~KB for activation buffers.

#styled-table(
  columns: (auto, auto),
  header: ([Metric], [Value]),
  [Inference time], [42 $mu$s],
  [Weight memory], [1.8 KB],
  [Activation memory], [0.4 KB],
  [Power consumption (MCU)], [3.1 mW],
  [Quantization error vs. float32], [< 0.002% FS],
)

== Long-Term Stability

The sensor was installed on a CNC milling machine for continuous process monitoring. Every 30~days, we performed a spot-check calibration using a portable reference load cell traceable to METAS. Over 12~months, the maximum observed drift in any channel was 0.008% FS, within the sensor's inherent drift specification. The neural network compensation remained effective without retraining.

= Discussion

The results demonstrate that even a very compact neural network can capture the nonlinear cross-talk behavior of a multi-axis force sensor with high fidelity. Several aspects merit discussion.

== Model Interpretability

While the neural network is a "black box," we can gain insight by analyzing the learned weight matrices. The first hidden layer's weights reveal that the network has learned to form linear combinations similar to the decoupling matrix, with the subsequent layers adding nonlinear corrections. This is consistent with the physical expectation that cross-talk is predominantly linear with small nonlinear perturbations.

== Comparison with Polynomial Models

A natural question is whether polynomial regression could achieve similar results without the complexity of a neural network. We tested polynomial models of orders 2 through 5. The second-order model achieves 0.08% FS cross-talk --- better than linear but substantially worse than the neural network. Higher-order polynomials overfit the training data despite regularization, due to the curse of dimensionality in the 7-dimensional input space.

== Limitations

The current approach requires a comprehensive calibration dataset covering the full operating range. For sensors with very high axis counts (e.g., tactile arrays), the calibration effort scales poorly. Transfer learning from a generic sensor model could mitigate this, but we leave this for future work.

= Conclusion

We have presented a machine learning-assisted calibration framework for multi-axis force sensors that reduces cross-talk errors by approximately 20$times$ compared to conventional linear decoupling. The neural network model is compact enough for real-time embedded deployment on low-cost microcontrollers and maintains its accuracy over 12~months of industrial use. The GUM-compliant uncertainty analysis ensures metrological traceability, bridging the gap between machine learning and legal metrology requirements.

Future work will explore transfer learning to reduce calibration effort for new sensor instances and extend the framework to dynamic (oscillating) loads where frequency-dependent effects become significant.

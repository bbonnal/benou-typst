#import "../lib.typ": paper, styled-table, fig, code-block

#show: paper.with(
  title: "Efficient Feature Extraction Using Adaptive Wavelet Transforms",
  authors: (
    (name: "Benjamin Bonnal", affiliation: 1, email: "benjamin.bonnal@petitpierre.ch"),
    (name: "Alice Dupont", affiliation: 2, email: "alice@example.org"),
  ),
  affiliations: (
    "Benou, Lausanne, Switzerland",
    "EPFL, Lausanne, Switzerland",
  ),
  abstract: [
    We present a novel approach to feature extraction in time-series data using adaptive wavelet transforms. Our method dynamically selects wavelet bases that maximize information content for downstream classification tasks. Experiments on three benchmark datasets show a 12% improvement in classification accuracy compared to fixed-basis approaches, with comparable computational cost. The proposed method is particularly effective for non-stationary signals where traditional Fourier-based methods underperform.
  ],
  keywords: ("wavelet transform", "feature extraction", "time-series classification", "adaptive signal processing"),
  accent: rgb("#1a5276"),
)

= Introduction

Feature extraction remains a fundamental challenge in time-series analysis. Traditional approaches rely on fixed basis functions --- Fourier transforms for frequency-domain features, or predetermined wavelet families for multi-resolution analysis. However, real-world signals are often non-stationary, and a single fixed basis may not capture the relevant structure across all segments of a signal.

In this work, we propose an adaptive wavelet transform (AWT) that learns task-specific basis functions from training data. Our contributions are:

+ A differentiable parameterization of wavelet basis functions suitable for gradient-based optimization.
+ A training procedure that jointly optimizes wavelet parameters and classifier weights.
+ Extensive experiments demonstrating state-of-the-art results on benchmark datasets.

= Related Work

Adaptive wavelet methods have been explored in several contexts. Smith et al. proposed a data-driven wavelet selection criterion based on entropy minimization. More recently, deep learning approaches have shown promise in learning time-frequency representations end-to-end.

= Method

== Wavelet Parameterization

We parameterize the mother wavelet $psi$ as a modulated Gaussian:

$ psi(t) = (alpha t^2 + beta) e^(-gamma t^2) cos(omega_0 t + phi) $

where $alpha, beta, gamma, omega_0, phi$ are learnable parameters.

== Optimization

The full objective function combines classification loss with a regularization term:

$ cal(L) = cal(L)_"cls" + lambda ||Theta - Theta_0||^2_2 $

where $Theta$ represents the wavelet parameters and $Theta_0$ is a Morlet initialization.

= Experiments

#styled-table(
  columns: (1fr, auto, auto, auto),
  header: ([Dataset], [Fixed WT], [AWT (Ours)], [Improvement]),
  [ECG200], [87.3%], [93.1%], [+5.8%],
  [FordA], [91.2%], [95.4%], [+4.2%],
  [Earthquakes], [74.8%], [82.1%], [+7.3%],
  caption: [Classification accuracy on benchmark datasets.],
)

Results demonstrate consistent improvement across all three datasets, with the largest gains on the Earthquakes dataset, which contains highly non-stationary signals.

= Conclusion

We have shown that adaptive wavelet transforms can significantly improve feature extraction for time-series classification. Future work will explore multi-scale extensions and applications to streaming data.

SDR Spectrum Sensing Benchmark (MATLAB)

Evaluates and compares four spectrum sensing techniques on baseband IQ signals under varying SNR levels and Rayleigh multipath fading channels:
- Detectors implemented: Energy detection, autocorrelation-based detection, phase variance detection, and cyclostationary feature detection (at 2*Fc).
- Channel and noise model: Configurable SNR sweeps (e.g., 10, 0, -10 dB), additive white Gaussian noise (AWGN), and multipath fading across L taps (L = 1 ideal up to L = 7).
- Signal loader and visualization: Binary IQ baseband reader (load_bbfile), power spectral density (PSD) plots via Welch's method, multi-metric subplots, and energy vs. cyclostationary comparisons.

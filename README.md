# Three-level (stacked) coupled half-bridge LLC converter

A simulation study that extends the coupled half-bridge LLC converter of Zhao et al. (IEEE TPEL, Nov. 2026) to a three-level version built from two stacked half-bridges on a split 680 V input. The tanks, transformers, rectifier and 90 kHz operating point are kept identical, so the two converters can be compared directly.

**Main result:** with a 5 % mismatch in Cr and Lm, the current-sharing error falls from 0.6–2.4 % (paper's converter, simulated) to 0.06–0.3 % (three-level), while each switch still blocks only 340 V and switch conduction loss halves.

![Comparison table](figures/two_vs_three_level_comparison_table.png)

## The two converters

| | Two-level (paper) | Three-level (this work) |
|---|---|---|
| Input | 340 V, one C_in | 680 V, C_in1 + C_in2 in series (midpoint N) |
| Switches | S1, S2 (one half-bridge) | S1–S4 (two stacked half-bridges) |
| Voltage each switch blocks | 340 V | 340 V (Vin/2) |
| Current through each switch | both tanks | one tank |
| Shared inductor Ls | switch node M → X | X → midpoint N |
| Tank drive | ±170 V | ±170 V (0 V level available with phase shift φ) |
| Current sharing | component matching + shared Ls | series input capacitors force equal power per cell |

Resonant tank (both): Ls = 8.8 µH, Cr = 178 nF, Lm = 270 µH, transformers 18:5:5, resonance f_r = 1/(2π√(2Ls·Cr)) ≈ 90 kHz. Output 48 V, 1 kW.

## Results (Simscape, 90 kHz, open loop)

| Load | Efficiency, two-level | Efficiency, three-level | Sharing error, two-level | Sharing error, three-level |
|---|---|---|---|---|
| 20 % | 98.7 % | 98.8 % | 1.79 % | 0.15 % |
| 30–75 % | ~98.5–98.8 % | about the same | 2.1–2.4 % | 0.06–0.09 % |
| 100 % | 98.13 % | 98.35 % | 2.40 % | 0.06 % |

Efficiencies are optimistic in absolute terms (no core, switching or gate-drive loss in either model); only the comparison is meaningful. Details, limitations and the 10 % load point are in [docs/results.md](docs/results.md).

## Repository layout

```
matlab/    parameter files, gate function, comparison and plotting scripts
models/    Simulink/Simscape models: LLC_CONVERT.slx (two-level), LLC_DESIGNED.slx (three-level)
results/   saved sweep results (.mat) behind the plots
python/    analytical checks (FHA, ODE model) and the scripts that drew the figures
figures/   slide-ready figures (white background)
docs/      results, related work
```

## How to run (MATLAB R2023a or newer, Simscape Electrical)

1. In MATLAB, add both folders to the path: `addpath('matlab', 'models')` from the repo root.
2. To open a model by hand, first run its parameter file so the block variables exist: `llc_params` for `LLC_CONVERT.slx`, `llc3l_params` for `LLC_DESIGNED.slx`.
3. Run `compare_models.m`. It loads each model's parameter file itself, sweeps load and frequency for both models, saves `comparison_results.mat` and plots efficiency and sharing error. The models already contain the *To Workspace* blocks it reads (`vin`, `iin`, `vo`, `io`, `io1`, `io2`).
4. The results used in the figures are saved in `results/`.
5. Presentation figures: `presentation_plots_analytical.m` (formula-based, no simulation), `presentation_plots_sweeps.m`, `presentation_plots_waveforms.m`, and `gain_vs_frequency.m`.

Solver notes: variable-step with MaxStep 2e-8 for efficiency runs; for long fixed-step runs use 5e-8 with sample-based Pulse Generators (`Ts_sim` in `llc3l_params.m`). Turn off Simscape logging to keep memory use down.

## Figures

| | |
|---|---|
| ![](figures/full_bridge_vs_three_level_circuit.png) | ![](figures/resonance_formula_slide.png) |
| ![](figures/waveforms_modes_light.png) | ![](figures/waveforms_modes_three_level.png) |

## Reference

Base paper (not included in this repository): Zhao et al., "Coupled Half-Bridge LLC Resonant Converter With Reduced Switches and Current Sharing Ability," *IEEE Transactions on Power Electronics*, vol. 41, no. 11, Nov. 2026.

Related work is listed in [docs/related_work.md](docs/related_work.md).

## Authors

C. Sri Tej Reddy and team — B.Tech EEE, Amrita Vishwa Vidyapeetham, Coimbatore. Power Electronics course project, 2026.

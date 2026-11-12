# Three-level coupled LLC vs the paper's coupled half-bridge LLC: simulation results

Base paper: Zhao et al., "Coupled Half-Bridge LLC Resonant Converter With Reduced Switches and Current Sharing Ability", IEEE Transactions on Power Electronics, vol. 41, no. 11, Nov. 2026.

## Proposed topology: stacked (series half-bridge) three-level coupled LLC
- Input 680 V split by Cin1/Cin2 (midpoint N). Upper cell S1/S2 drives node A, lower cell S3/S4 drives node C.
- Tank 1: A -> Cr1 -> T1 primary -> X. Tank 2: C -> Cr2 -> T2 primary -> X. Shared Ls: X -> N.
- Tank, transformers (18:5:5) and rectifier identical to the paper; each switch blocks 340 V (Vin/2).
- Equivalent tank drive can take three levels (+Vin/4, 0, -Vin/4); the zero level appears only with a phase shift phi between the cells.
- Gates: S1 and S3 in phase, S2 and S4 complementary, 300 ns dead time, 90 kHz, phi = 0 (passive balancing only).

## Simulation setup (Simscape)
- Mismatch: Cr2 = 1.05 Cr1, Lm2 = 1.05 Lm1 (the paper's simulation case).
- Cin1 = Cin2 = 2 uF (20 uF settled too slowly at light load).
- Device models identical in both converters: diodes Vf 0.5 V / Ron 0.015 ohm; MOSFET Rds(on) 0.1 ohm, off conductance 1e-8 S; body diode 0.9 V / 0.05 ohm.
- Not modelled in either: core loss, turn-off switching loss, gate drive, winding resistance.
- Variable-step solver, MaxStep 2e-8, runs of at least 40 ms, averaged over the last 2 ms.

## Results (90 kHz, open loop)

| Load | Efficiency, two-level | Efficiency, three-level | Sharing error, two-level | Sharing error, three-level |
|---|---|---|---|---|
| 10 % | 98.1 % | 99.0 %* | 0.63 % | 0.30 % |
| 20 % | 98.7 % | 98.8 % | 1.79 % | 0.15 % |
| 30-75 % | ~98.5-98.8 % | about the same | 2.1-2.4 % | 0.06-0.09 % |
| 100 % | 98.13 % | 98.35 % | 2.40 % | 0.06 % |

\* The 10 % point is the least reliable: at 100 W a 0.5 W averaging error is already 0.5 percentage points, and the conduction-loss mechanism below explains only about 0.25-0.3 points of the gap.

Full-load loss estimate: 18.2 W (two-level) vs 16.1 W (three-level); switch conduction 4.2 W vs 2.1 W.

The paper's measured sharing error: 4.94 % (20 % load), 3.28 % (50 %), 3.59 % (75 %), 3.80 % (100 %). The paper's measured efficiency peaks at 97.1 % (80 % load), 96.4 % at full load.

## Why
- **Current sharing:** Cin1 and Cin2 are in series, so in steady state both cells draw the same average current and, at equal cell voltages, process equal power. That forces near-equal tank output currents regardless of Cr/Lm mismatch (input-series, output-parallel natural balancing). The midpoint balancing time constant scales roughly as C_in·Vin²/P, so it is fast at full load and slow at light load, which is why 2 uF input capacitors are used.
- **Efficiency:** each switch carries one tank's current instead of the sum, so switch conduction loss halves (about 2 W saved at full load, about +0.22 percentage points). The magnetizing current is the same in both converters; only its path through the switches changes.

## Limitations
1. Absolute efficiencies are optimistic (no core, switching or gate-drive loss); only the comparison between the two converters is meaningful.
2. Different operating points: three-level at 680 V with 4 switches vs two-level at 340 V with 2 switches; each switch blocks 340 V in both.
3. Only one mismatch case tested; the paper's worst light-load case is Cr +5 %, Lm -5 % (its Fig. 7a).
4. Midpoint self-balancing is slow at light load; load-step behaviour not yet tested.
5. Simulation only; no hardware.

## Observations about the base paper
- Passive sharing only, with no adjustable element; sharing degrades at light load (its Fig. 7a).
- The two branches are effectively paralleled through Cr only while the diodes conduct, so Cr tolerance maps almost directly into current error.
- No output ripple cancellation (both rectified currents are in phase).
- The switches and Ls carry both tanks' current; no redundancy; full Vin switch stress.
- Eq. (7) treats Ls per circuit although it carries both branch currents; the mismatch analysis ignores leakage inductance and turns ratio.
- No soft start described (a hard start gives a large output overshoot in simulation).
- Fig. 9 simulation magnitudes look inconsistent with 1 kW at 48 V; Figs. 10 and 11 share the same caption.

## Possible next steps
- Worst-case mismatch run (Lm2 = 0.95 Lm1) for both models.
- Half-to-full load-step test: Io1, Io2, VCin1, VCin2.
- Active phase-shift (phi) current-sharing loop (gains already in `llc3l_params.m`).

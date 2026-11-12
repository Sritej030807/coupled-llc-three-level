# Related work (for positioning a conference paper)

Stacked half-bridges on a split input, half-bus switch stress and natural current sharing are all published ideas. The contribution of this project is applying them to the coupled (common-inductor) converter of Zhao et al. (2026), with the shared inductor returned to the midpoint, and comparing the two under identical tanks and mismatch.

| Work | What it does | How it differs from this project |
|---|---|---|
| Half-bridge LLC series resonant converter employing two transformers ([ResearchGate](https://www.researchgate.net/publication/261535465_Analysis_and_design_of_a_half-bridge_LLC_series_resonant_converter_employing_two_transformers)) | Two series half-bridge legs, split capacitors, switch stress Vin/2, equal load sharing between two transformers | Closest prior art. Check how its tanks/transformers connect; no shared inductor to the midpoint is expected |
| Lee & Moon, IEEE TPEL 2012, three-level LLC SRC ([PDF](https://koasas.kaist.ac.kr/bitstream/10203/101608/1/000302184600027.pdf)) | Two half-bridges in series sharing one resonant inductor and one transformer | Single transformer, so no tank-to-tank sharing |
| Kirshenboim & Peretz, IEEE TPEL 2018 ([BGU](https://cris.bgu.ac.il/en/publications/combined-multilevel-and-two-phase-interleaved-llc-converter-with/)) | Two-phase LLC with a flying capacitor: lower switch stress, automatic current balancing | Flying capacitor instead of stacked cells |
| Tada, Uno & Sato, IEEE Access 2020 (DOI 10.1109/ACCESS.2019.2963281) | Three-phase interleaved LLC, two flying capacitors, capacitive current balancing, reduced switch stress | Three-phase, flying capacitors |
| Zhao Q. et al., Scientific Reports 2024 ([PMC](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC11255329/)) | Single-bridge interleaved three-level LLC with current sharing; error up to 12 % at 10 % tolerance | Benchmark for sharing error |
| Jin, Liu, Ruan & Meng, IEEE ECCE 2014 | Multi-phase multi-level LLC, switch stress Vin/n | Modular multi-phase structure |
| Wang, Chen, Liu et al., IEEE TPEL 2017 (DOI 10.1109/TPEL.2016.2626312) | Common-inductor multiphase LLC, < 0.5 % sharing error at full load | The coupling idea the base paper builds on |

Before submitting: read the first three in full, and check the target conference's rules on simulation-only results.

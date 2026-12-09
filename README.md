# FinKey

**Physically gated, information-theoretic transaction authorization against AI-enabled cryptanalysis**

[![MATLAB](https://img.shields.io/badge/MATLAB-R2023b%2B-orange)](https://www.mathworks.com/products/matlab.html)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Paper](https://img.shields.io/badge/paper-IEEE%20TCAS--II%20(submitted)-informational)](paper/)

This repository contains the complete MATLAB simulation behind the brief
*"FinKey: Physically Gated, Information-Theoretic Transaction Authorization Against AI-Enabled Cryptanalysis"*
by **Nuruzzaman Faruqui** (Monash University and Daffodil International University) and **Nikhil Patel** (Deloitte Consulting LLP),
submitted to *IEEE Transactions on Circuits and Systems II: Express Briefs*.
Every number, figure and table in the paper is produced by the code here.

---

## The idea in one line

> **AI can fake any signal, but it cannot plug in a key.**

Financial regulators now treat frontier artificial intelligence (AI) as a credible threat to the encryption that protects digital banking.
FinKey removes that dependency. A payment can be authorized only when:

1. **Real electrical power** reaches a power-gated **Fin Domain** on the processor through dedicated **Fin Pins**, supplied by the user's physical key and verified by a voltage-and-current **power-good check**.
2. A second key, held by a **bank official**, physically powers the bank's verification gate.
3. The transaction carries a **one-time polynomial Message Authentication Code (MAC)** drawn from a pre-shared, truly random code pool. Any forgery succeeds with probability at most *L/p* ≈ 3.5 × 10⁻¹⁸, whatever the attacker's computing power.

![FinKey hardware concept](docs/figures/fig1_hardware.png)

![Architecture and protocol](docs/figures/fig2_architecture.png)

---

## Results

Under a threat model in which the attacker controls the network, holds every past secret and has unlimited computation, but has **no physical access**:

| Attacker | Attempts | Successes against FinKey | 95% upper bound | B1 static key | B2 rolling code |
|---|---:|---:|---:|---:|---:|
| A1 Replay | 10,000,000 | 0 | 3.0 × 10⁻⁷ | 0% | 0% |
| A2 Signal forger | 10,000,000 | 0 | 3.0 × 10⁻⁷ | 0% | 0% |
| A3 Learned predictor | 4,992 | 0 | 6.0 × 10⁻⁴ | n/a | 100% |
| A4 Host malware | 10,000,000 | 0 | 3.0 × 10⁻⁷ | 100% | 100% |
| A5 Signal injector | 1,000,000 | 0 | 3.0 × 10⁻⁶ | 100%\* | 100%\* |
| A6 Omniscient AI | 10,000,000 | 0 | 3.0 × 10⁻⁷ | 100% | 100% |

\*B1 and B2 have no physical check, so any approval signal passes.

- **Physical layer:** all 100,000 genuine keys passed the power-good check (5.05–5.11 ms after insertion). None of 1,000,000 copied logic signals passed.
- **Learned predictors:** a Long Short-Term Memory (LSTM) network and a transformer both learn the rolling code to 100% within three epochs, and stay at chance (6.3% and 5.8%, chance 6.25%) on FinKey codes.
- **Fail-safe:** pulling a key halts the Fin Domain in a median 47.5 µs (maximum 79.5 µs). No tag was produced after removal in 10,000 trials.
- **Formal verification:** exhaustive explicit-state model checking shows five safety properties hold for the design, and catches each of six deliberately injected faults.

![Real power versus a copied signal](docs/figures/fig3_waveforms.png)

| Attack resistance | Learned predictors |
|---|---|
| ![Attacks](docs/figures/fig5_attacks.png) | ![Predictors](docs/figures/fig6_predictor.png) |

![Fail-safe and cost](docs/figures/fig4_failsafe.png)

---

## Quick start

```matlab
cd matlab
T   = test_crypto();        % unit tests for the crypto core (about 10 s)
RES = run_all('quick');     % every experiment at reduced size (about 2 min)
RES = run_all();            % full experiments as in the paper (about 3 min)
make_figures();             % figures/*.pdf, figures/*.png and tables/*.tex
```

Results are saved to `matlab/results/`, figures to `matlab/figures/` and LaTeX tables to `matlab/tables/`.
The full run in the paper was produced with MATLAB R2026b on MATLAB Online.

### Requirements

| Product | Used for |
|---|---|
| MATLAB R2023b or later | everything |
| Deep Learning Toolbox | E3 (LSTM and transformer predictors) |
| Statistics and Machine Learning Toolbox | `kstest`, `prctile`, `poissrnd`, `exprnd` |
| Symbolic Math Toolbox (optional) | exact big-integer check of the modular multiply in `test_crypto` |

No Simulink models are needed. The circuit, protocol, network and bank are all modelled in plain MATLAB, so the code runs anywhere MATLAB does.

---

## Experiments

| ID | Script | Question | Paper |
|---|---|---|---|
| E1 | `run_E1.m` | Can attackers A1–A4 and A6 commit an unauthorized payment? Baselines B1 and B2 included. | Table I, Fig. 5 |
| E3 | `run_E3.m` | Can a deep network predict the next one-time code? | Fig. 6 |
| E4 | `run_E4.m` | Can a copied logic signal pass as real power? (attacker A5, ROC, waveforms) | Fig. 3 |
| E5 | `run_E5.m` | Does removing a key stop everything? | Fig. 4(a,b) |
| E6 | `run_E6.m` | Bank throughput and latency, tiered vs session powering | Fig. 4(c) |
| E8 | `run_E8.m` | Counter synchronisation under packet loss | Supplementary |
| MC | `run_verify.m` | Exhaustive model checking of P1–P5, plus six faulty designs | Table II |

## Code map

| File | Role |
|---|---|
| `finkey_params.m` | every parameter and its default value |
| `fk_p.m`, `fk_red.m`, `fk_mulmod.m`, `fk_addmod.m`, `fk_submod.m` | exact arithmetic modulo the Mersenne prime 2⁶¹ − 1 |
| `mac_poly.m` | one-time polynomial MAC (Wegman–Carter) |
| `otp_pool.m`, `fk_secure_rand.m`, `fk_secure_bits.m` | code pools from the operating system's cryptographic generator (stand-in for the key's TRNG) |
| `fk_encode.m` | transaction encoding into 8 message blocks |
| `fk_bank_accept.m`, `fk_bank_verify.m` | Bank Gate commit rule, shared by simulation and model checker |
| `fk_pin_sim.m`, `fk_test_schedule.m` | circuit-level Fin Pin model with the power-good check |
| `fk_fsm_step.m` | Fin Domain state machine, shared by simulation and model checker |
| `fk_model_check.m` | explicit-state breadth-first model checker |
| `fk_bm.m`, `fk_bm_predict.m`, `fk_bits61.m`, `fk_from_bits61.m` | Berlekamp–Massey linear predictor (attacker A3) |
| `fk_lcg_pool.m`, `fk_lcg_next.m` | baseline B2 rolling code and its state-recovery attack |
| `fk_attacker_rand.m` | the attacker's own random guesses |
| `fig*.m`, `make_figures.m`, `make_tables.m`, `fk_style.m`, `fk_save.m`, `fk_box.m`, `fk_arrow.m` | publication figures and tables |

---

## Threat model and limitations

The attacker has unlimited computation, full network control, every past packet and code, and malware on the user's main processor. The attacker cannot insert a physical key, place sustained power on a Fin Pin, be present inside the bank, or read unused codes inside a key's secure element.

The evaluation is behavioral, not transistor-level. Physical side-channel attacks on the key, code-pool distribution logistics and user-side issues (lost keys, usability) are outside the scope of this work. A field-programmable gate array (FPGA) prototype of the Fin Domain is the natural next step.

---

## Paper

The LaTeX source of the brief is in [`paper/`](paper/). To compile it, run `make_figures` and copy the six figure PDFs from `matlab/figures/` into `paper/figures/`.

```bibtex
@misc{faruqui2026finkey,
  author = {Faruqui, Nuruzzaman and Patel, Nikhil},
  title  = {{FinKey}: Physically Gated, Information-Theoretic Transaction
            Authorization Against {AI}-Enabled Cryptanalysis},
  year   = {2026},
  note   = {Submitted to IEEE Transactions on Circuits and Systems II: Express Briefs},
  url    = {https://github.com/NuruzzamanFaruqui/FinKey}
}
```

## AI-use disclosure

The authors used Claude to refine the initial codebase and later used Claude Code to generate code directly from their algorithms. Throughout the process, the code was reviewed by the authors. However, when the scope expanded significantly and the codebase grew larger, instead of checking everything line by line, the authors assessed whether the code aligned with their concepts. As a result, some code files were not reviewed as rigorously as others.

The initial draft of the paper was written by the authors. Later, the write-up was improved using Claude. The authors shared the improved version with ChatGPT and asked it to identify possible conceptual mistakes. ChatGPT identified several serious issues. However, after an in-depth manual analysis, the authors found that ChatGPT had raised these concerns without accounting for factors that the authors had already considered in their design. As a result, the issues identified by ChatGPT were considered differences in perspective rather than conceptual errors.

## Authors

- **Nuruzzaman Faruqui** (corresponding author), Faculty of Information Technology, Monash University, Clayton, VIC 3800, Australia, and Department of Software Engineering, Daffodil International University, Dhaka, Bangladesh. zaman.faruqui@monash.edu, ORCID [0000-0001-9306-9637](https://orcid.org/0000-0001-9306-9637)
- **Nikhil Patel**, Senior Member, IEEE. Senior Consultant, Deloitte Consulting LLP, USA. nikhil.patel@ieee.org, ORCID [0000-0001-6221-3843](https://orcid.org/0000-0001-6221-3843)

## License

[MIT](LICENSE)

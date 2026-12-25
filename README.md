# FinKey

**Physically gated, information-theoretic transaction authorization against AI-enabled cryptanalysis**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

This repository contains every experiment behind the paper *FinKey: Physically Gated, Information-Theoretic Transaction Authorization Against AI-Enabled Cryptanalysis*, submitted to *Computers and Electrical Engineering* (Elsevier).

**Authors:** Nuruzzaman Faruqui (Monash University, Australia), Nikhil Patel (School of Business, University of Dubuque, USA), Yun Zhao (The University of Sydney, Australia), Mahsa Salehi (Monash University, Australia), [Md Whaiduzzaman](https://research.torrens.edu.au/en/persons/wahid-whaiduzzaman/) (School of Technology, Torrens University Australia) and Levin Kuhlmann (Monash University, Australia).

**Corresponding author:** Nuruzzaman Faruqui (zaman.faruqui@monash.edu)

FinKey authorizes a payment only when a physical key delivers real electric current to dedicated pins on the processor, and when the payment carries a one-time message authentication code (MAC) from a truly random code pool. The experiments test this design at four levels: behavioral simulation (MATLAB), transistor-level simulation (ngspice), register-transfer-level (RTL) hardware (Verilog), and a comparison with existing authorization methods (Python).

---

## Repository layout

| Folder | Level | Contents |
|---|---|---|
| [`matlab/`](matlab/) | Behavioral | Fin Pin circuit model, protocol, attackers, baselines, learned predictors, bank model, sensitivity sweeps, protocol model checker |
| [`spice/`](spice/) | Transistor | ngspice netlist of one Fin Pin and its Monte Carlo analysis over three temperatures |
| [`hdl/`](hdl/) | RTL | Verilog Fin Domain, test benches, formal proof, fault injection and synthesis |
| [`comparison/`](comparison/) | Protocol | Five existing authorization methods attacked at the same six attacker levels |
| [`figures/`](figures/) | | Plotting scripts and figures made from the experiment outputs |

---

## Experiments and results

### Behavioral simulation (MATLAB)

| ID | Script | What it tests | Result |
|---|---|---|---|
| E1 | `matlab/run_E1.m` | Attackers A1–A4 and A6 against FinKey and two baselines (B1 static key, B2 rolling code) | 0 unauthorized commits for FinKey. B1 and B2 failed against malware and the omniscient attacker in every attempt. |
| E3 | `matlab/run_E3.m` | Long short-term memory (LSTM) and transformer networks predicting the next code from the previous 16 | Both learn B2 to 100% within three epochs. On FinKey codes they stay at chance: 6.3% and 5.8% (chance 6.25%). |
| E3b | `matlab/run_E3b.m` | The same test with 32 past codes and models four times wider | LSTM learns B2 in two epochs, transformer in three. On FinKey codes: 6.42% and 6.21%. |
| E4 | `matlab/run_E4.m` | Injected logic-level signals (attacker A5) against genuine keys | All 10⁵ genuine keys pass, 0 of 10⁶ injected signals pass. Minimum pin voltage under load: at most 2.07 V injected, at least 3.04 V genuine. |
| E5 | `matlab/run_E5.m` | Key removal at 10⁴ random instants, and before a random protocol step in 10⁴ runs | Halt after a median of 47.5 µs, at most 79.5 µs. No tag produced after removal. |
| E6 | `matlab/run_E6.m` | Bank throughput and latency (8 verification units, 5 officials) | Ordinary payments add a mean of 2 ms up to 6×10⁵ per hour. Payments above $10,000 take 4–37 s up to 3.4×10⁵ per hour. |
| E8 | `matlab/run_E8.m` | Counter synchronization under packet loss for look-ahead windows W = 1, 2, 3, 5, 8 | With W = 5: no desynchronization up to 5% loss, 4 per million at 10% loss. |
| E9 | `matlab/run_E9_sensitivity.m`, `run_E9_point.m` | One-at-a-time sweeps of V_g, R_T, C_d and T_on | No injected signal passes at any V_g, R_T or T_on. With C_d = 22 µF, 44 of 10⁵ pass at T_on = 0.5 ms and 0 at T_on = 1.0 ms. |
| MC | `matlab/run_verify.m` | Explicit-state model checking of safety properties P1–P5, then six faulty designs | All five properties hold. Each faulty design violates exactly the property its fault targets. |
| T | `matlab/test_crypto.m` | Unit tests of the modular arithmetic, MAC and code pool | All pass. |

Attack resistance (E1 and E4):

| Attacker | Attempts | FinKey successes | 95% upper bound | B1 | B2 |
|---|---:|---:|---:|---:|---:|
| A1 Replay | 10,000,000 | 0 | 3.0×10⁻⁷ | 0% | 0% |
| A2 Signal forger | 10,000,000 | 0 | 3.0×10⁻⁷ | 0% | 0% |
| A3 Predictor | 4,992 | 0 | 6.0×10⁻⁴ | n/a | 100% |
| A4 Host malware | 10,000,000 | 0 | 3.0×10⁻⁷ | 100% | 100% |
| A5 Signal injector | 1,000,000 | 0 | 3.0×10⁻⁶ | 100% | 100% |
| A6 Omniscient | 10,000,000 | 0 | 3.0×10⁻⁷ | 100% | 100% |

```matlab
cd matlab
test_crypto();          % unit tests
RES = run_all();        % E1, E3, E4, E5, E6, E8 and model checking
run_E3b();              % larger predictors
run_E9_sensitivity();   % parameter sweeps
make_figures();         % figures from the saved results
```

`run_all('quick')` runs every experiment at reduced size. Requires MATLAB with the Deep Learning Toolbox (E3, E3b) and the Statistics and Machine Learning Toolbox.

### Transistor-level simulation (ngspice)

`spice/fk_frontend.cir` models one Fin Pin with the current-limited source, contact resistance (0.05–0.5 Ω), decoupling capacitor (±20%), resistors with a 100 ppm/K temperature coefficient, a MOSFET test-load switch and a comparator with a ±10 mV offset. `spice/mc.py` runs the Monte Carlo analysis.

| Temperature | Genuine keys passed | Injected signals passed | Largest injected voltage | Smallest genuine voltage |
|---|---|---|---|---|
| −40 °C | 1,000 of 1,000 | 0 of 10,000 | 2.199 V | 3.006 V |
| 25 °C | 1,000 of 1,000 | 0 of 10,000 | 2.179 V | 3.010 V |
| 85 °C | 1,000 of 1,000 | 0 of 10,000 | 2.267 V | 3.006 V |

```bash
cd spice
python3 mc.py 1000 10000 2026    # genuine keys, injected signals, seed
```

Raw samples are in `mc_samples_1000_10000.json` and the summary in `mc_results_1000_10000.json`.

### RTL hardware (Verilog)

| Test | Files | Result |
|---|---|---|
| MAC engine against an independent reference | `hdl/tb/run_tb.sh` | 1,001 test vectors, 0 mismatches, 10 cycles per tag |
| Power-good controller co-simulated with the pin model | `hdl/tb/run_tb.sh` | RTL matches the cycle-exact model in all 4,800 cycles. Genuine key: power-good after 5.07 ms. Injected signal: never. |
| Formal proof of seven safety rules (k-induction, Z3) | `hdl/formal/run_formal.sh` | All rules hold in every reachable state. A cover check reaches a valid tag. |
| Fault injection | `hdl/formal/run_formal.sh` | Each of five broken designs is caught with a counterexample. |
| Synthesis | `hdl/synth/run_synth.sh` | Artix-7 XC7A35T: 2,447 LUTs (11.8%), 703 flip-flops (1.7%), 17 DSP48E1 (18.9%). SkyWater 130 nm: 45,955 cells, 0.254 mm² before layout. |

```bash
cd hdl
bash tb/run_tb.sh
bash formal/run_formal.sh
bash synth/run_synth.sh /path/to/sky130_fd_sc_hd__tt_025C_1v80.lib
```

Requires Icarus Verilog, Yosys, yosys-smtbmc and Z3. Logs are written to `hdl/formal/logs/` and the synthesis reports to `hdl/synth/`.

### Comparison with existing methods (Python)

`comparison/cmp.py` attacks five existing authorization methods at the same six attacker levels. It uses real cryptography: an HMAC-based one-time password (HOTP, RFC 4226), ECDSA P-256 signatures with and without a trusted display, ML-DSA-44 (FIPS 204) and a 64-stage arbiter physical unclonable function (PUF) with a logistic-regression modeling attack.

| Method | A1 | A2 | A3 | A4 | A5 | A6 | Overall |
|---|---:|---:|---:|---:|---:|---:|---:|
| HOTP token | 100 | 99.999 | 100 | 0 | 0 | 0 | 50.0 |
| FIDO2-style key | 100 | 100 | 100 | 0 | 0 | 0 | 50.0 |
| Trusted-display signer | 100 | 100 | 100 | 100 | 0 | 0 | 66.7 |
| PUF authentication | 100 | 100 | 0 | 0 | 0 | 0 | 33.3 |
| ML-DSA signer | 100 | 100 | 100 | 0 | 0 | 0 | 50.0 |
| **FinKey** | **100** | **100** | **100** | **100** | **100** | **100** | **100** |

Defense rate in percent. Raw counts are in `comparison/cmp_results.json`.

```bash
cd comparison
pip install -r requirements.txt
python3 cmp.py    # N=10000 trials per level, NPQ=1000 for ML-DSA
```

---

## Citation

```bibtex
@misc{faruqui2026finkey,
  author = {Faruqui, Nuruzzaman and Patel, Nikhil and Zhao, Yun and Salehi, Mahsa and Whaiduzzaman, Md and Kuhlmann, Levin},
  title  = {{FinKey}: Physically Gated, Information-Theoretic Transaction Authorization Against {AI}-Enabled Cryptanalysis},
  year   = {2026},
  note   = {Submitted to Computers and Electrical Engineering},
  url    = {https://github.com/NuruzzamanFaruqui/FinKey}
}
```

## License

MIT. See [LICENSE](LICENSE).

# VL-404 Course Project: Folded Cascode OTA with Inductor (SCL 180 nm CMOS)

## School of Computing and Electrical Engineering (SCEE), IIT Mandi

**Course:** VL-404 — CMOS Analog IC Design  
**Group:** 17  
**Authors:**
- Kripa Kanodia (`B24489`) — `b24489@students.iitmandi.ac.in`
- Neha Vinjamuri (`B24494`) — `b24494@students.iitmandi.ac.in`
- Nishi Kumari (`B24495`) — `b24495@students.iitmandi.ac.in`

**Technology & Platform:** SCL 180 nm Bulk CMOS (`VDD = 1.8 V`) · Cadence Virtuoso / Spectre

---

## Project Overview

This repository contains the schematic designs, Spectre netlists, Cadence Virtuoso simulation exports (`.csv`), waveform captures, MATLAB/Python plotting scripts, LaTeX IEEE technical report, compressed PDF report (`< 10 MB`), and 30-slide presentation deck for the **Design and Performance Analysis of a Folded Cascode Operational Transconductance Amplifier (OTA) with Inductor**.

### Target Design Specifications
- **CMOS Process:** SCL 180 nm Bulk CMOS
- **Supply Voltage:** `1.8 V`
- **Target Open-Loop DC Gain:** `>= 40 dB`
- **Target Unity-Gain Bandwidth (UGBW):** `>= 1 GHz`

### Architecture & Schematics

| Top-Level Testbench (`L0, L1` Inductive Feedback) | Transistor-Level Folded Cascode OTA Core |
| :---: | :---: |
| ![Top-Level Testbench](schematics/cadence_top_level_testbench.png) | ![Transistor-Level Schematic](schematics/schematic_transistor_ota.png) |

---

## Repository Structure

```text
.
├── report/                         # IEEE LaTeX report sources & compressed PDF (< 10 MB)
│   ├── Analog_project_report_2.pdf
│   ├── report_folded_ota.tex
│   └── Folded_Cascode_OTA_IEEE_Report.tex
├── presentation/                   # 30-slide project evaluation deck (.pptx + .pdf)
│   ├── Design_and_Performance_Analysis_of_Folded_Cascode_OTA_with_Inductor.pptx
│   └── Design_and_Performance_Analysis_of_Folded_Cascode_OTA_with_Inductor.pdf
├── schematics/                     # Cadence Virtuoso & XCircuit schematics (PNG/JPG/SVG/EPS)
├── netlist/                        # Spectre netlists (.scs) & OCEAN simulation script (.ocn)
├── data/                           # 20 Cadence Spectre CSV exports (Nominal, PVT, Monte Carlo)
├── figures/
│   ├── cadence_screenshots/        # 29 original Cadence Virtuoso waveform & histogram captures
│   ├── ota_figures/                # 79 publication-quality MATLAB plots (Nominal, PVT, MC)
│   └── individual_figures/         # 25 standalone nominal/PVT/MC figures
└── scripts/                        # MATLAB plotting scripts (.m) & Python automation/XCircuit scripts (.py)
```

---

## Project Evaluation Coverage (16 Marks)

1. **Correct Schematic with Inductor (4 Marks):** Top-level differential balun testbench with inductive feedback/peaking (`L0, L1`) and full transistor-level folded cascode core with biasing and CMFB (`schematics/`, `netlist/`).
2. **Nominal Analysis — Magnitude, Phase, Noise, Bandwidth & Power (4 Marks):** AC gain/magnitude, phase response, 0 dB UGBW crossover, input-referred noise, output-referred noise, Noise Figure, Noise Factor, Noise Gain, and DC power (`data/`, `figures/`).
3. **Monte Carlo (MC) Analysis (4 Marks):** 200-run process + mismatch statistical histograms across DC gain, phase margin, UGBW, GBW, DC power, input/output noise, and Noise Figure (`data/*_mc.csv`, `figures/`).
4. **PVT Corner Analysis (4 Marks):** Multi-corner sweeps across process corners (`TT`, `FF`, `SS`, `FS`, `SF`), supply voltage (`1.62 V`, `1.80 V`, `1.98 V`), and temperature (`-40 °C` to `+125 °C`) for all performance parameters (`data/*_pvt.csv`, `figures/`).

---

## Quick Usage

### 1. Re-generate Plots from Cadence CSV Data (MATLAB)
Open MATLAB in the repository root (or add `data/` to path) and run the scripts inside `scripts/`:
- `scripts/plot_folded_ota_all.m`
- `scripts/generate_individual_figures.m`
- `scripts/plot_mc_noise_from_cadence.m`
- `scripts/plot_nominal_ugbw_cross.m`

### 2. Report & Slides
- **Project Report PDF (< 10 MB):** [`report/Analog_project_report_2.pdf`](report/Analog_project_report_2.pdf)
- **Project Presentation Slides:** [`presentation/Design_and_Performance_Analysis_of_Folded_Cascode_OTA_with_Inductor.pdf`](presentation/Design_and_Performance_Analysis_of_Folded_Cascode_OTA_with_Inductor.pdf)

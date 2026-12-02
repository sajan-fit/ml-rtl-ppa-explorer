# ML-Based RTL PPA Explorer

## Project Overview
This project explores machine learning-based prediction of Power, Performance, and Area (PPA) characteristics of digital adders from RTL design configurations.

The project compares Ripple Carry Adder (RCA), Carry Lookahead Adder (CLA), and Carry Select Adder (CSLA) using the SKY130 HD standard-cell library.

## Objectives
- Implement and verify parameterized Verilog adders.
- Synthesize RTL designs using Yosys.
- Estimate mapped cell area using SKY130 HD.
- Analyze timing using OpenSTA.
- Build a dataset from synthesis and timing results.
- Train machine learning models to predict area and critical delay.

## Adders Implemented
- Ripple Carry Adder (RCA)
- Carry Lookahead Adder (CLA)
- Carry Select Adder (CSLA)

## Tools and Technologies
- Verilog HDL
- Icarus Verilog
- Yosys
- OpenSTA
- SKY130 HD PDK
- Python
- NumPy and Pandas
- Scikit-learn
- Matplotlib

## Experimental Results
The current dataset contains 10 design configurations across 8-bit and 16-bit adders.

The measured outputs include:
- Mapped standard-cell area (µm²)
- Critical path delay (ns)
- Worst timing slack (ns)
- Mapped cell count

All 10 configurations passed the configured timing constraint.

## Machine Learning
The following models are evaluated:
- Linear Regression
- Decision Tree
- Random Forest

Leave-One-Out Cross-Validation (LOOCV) is used for model evaluation.

Area prediction currently shows promising preliminary results. Delay prediction remains challenging, with negative R² scores across the evaluated models.

The dataset is small, so the results should be treated as a proof of concept rather than reliable generalization.

## Project Structure
- `rtl/` – Verilog adder implementations
- `testbench/` – Functional verification testbenches
- `simulation/` – Simulation outputs
- `synthesis/` – Synthesized and technology-mapped netlists
- `reports/` – Timing and PPA reports
- `dataset/` – Raw and processed datasets
- `scripts/` – Dataset generation and validation scripts
- `ml/` – Model training, evaluation, and plots

## Running the ML Models

Activate the Python environment:

```bash
source .venv/bin/activate

# DAC Resolution Study: 10-bit vs 8-bit vs 6-bit

## Project Overview

This project explores how reducing the resolution of a Digital-to-Analog Converter (DAC) affects its output voltage and accuracy using the VSDBabySoC platform.

A DAC converts digital binary data into an equivalent analog voltage. The number of bits determines how many distinct digital values can be represented. Higher resolution provides smaller voltage steps, while lower resolution produces larger voltage steps and generally higher quantization error.

In this experiment, the original 10-bit DAC was studied and compared with modified 8-bit and 6-bit implementations.

The work includes handwritten theoretical predictions, Verilog modifications, simulation using Icarus Verilog, waveform analysis using GTKWave, and Python-based output error comparison.

## Objectives

- Understand the working principle of a Digital-to-Analog Converter.
- Study the original 10-bit DAC in VSDBabySoC.
- Compare 10-bit, 8-bit and 6-bit DAC configurations.
- Understand MSB selection and the effect of discarding LSBs.
- Calculate theoretical LSB size, maximum quantization error and RMS quantization error before simulation.
- Verify DAC behaviour through Verilog simulation and waveform analysis.
- Compare measured output differences with theoretical predictions.

## 1. Hand-Drawn Block Diagram / Pictorial Explanation

The following diagram was drawn by hand to illustrate the experiment.

It shows how the original 10-bit digital input is supplied to three DAC configurations:

- 10-bit DAC: Uses all ten input bits.
- 8-bit DAC: Uses the upper eight bits, `RV_TO_DAC[9:2]`.
- 6-bit DAC: Uses the upper six bits, `RV_TO_DAC[9:4]`.

The outputs are compared to understand how reducing the DAC resolution affects the analog voltage.

<img width="1116" height="1600" alt="Hand-drawn DAC resolution study block diagram" src="https://github.com/user-attachments/assets/45716bfd-280b-43fe-aa34-828d49e03c94" />

## 2. Handwritten Predictions, Calculations and Step 4

Theoretical predictions were calculated by hand before performing the modified simulations, as required by the assignment.

### 2.1 Handwritten Predictions and Calculations

The calculations include:

- LSB voltage step size.
- Maximum quantization error (LSB/2).
- RMS quantization error (LSB/sqrt(12)).

The reference voltage used was 3.3 V.

![Handwritten theoretical predictions and calculations](images/step_3.jpeg)

### 2.2 Handwritten Step 4 Solution

The measured error between the 6-bit and 10-bit DAC outputs was compared with the theoretical RMS quantization error.

The analysis explains why the measured result differs from the ideal theoretical prediction, considering input-code distribution and truncation of the least significant bits.

![Handwritten Step 4 analysis and solution](images/step_4.jpeg)

## 3. DAC Resolution and Implementation

The original VSDBabySoC design provides a 10-bit digital signal:

`RV_TO_DAC[9:0]`

Three DAC resolutions were studied using the same original digital input.

| Configuration | Input bits | Number of codes |
|---|---|---:|
| 10-bit DAC | `RV_TO_DAC[9:0]` | 1024 |
| 8-bit DAC | `RV_TO_DAC[9:2]` | 256 |
| 6-bit DAC | `RV_TO_DAC[9:4]` | 64 |

The lower-resolution configurations discard the least significant bits while retaining the most significant bits.

The DAC conversion scaling was adjusted according to the maximum digital code for each resolution to maintain the full-scale voltage range.

### 3.1 Source Code

The complete Verilog, TL-Verilog, testbench and Python comparison source files are included in this repository.

| Source file | Purpose |
|---|---|
| `src/module/avsddac.v` | 8-bit DAC implementation |
| `src/module/avsddac_6bit.v` | 6-bit DAC implementation |
| `backup/original/avsddac.v` | Original 10-bit DAC implementation |
| `src/module/vsdbabysoc.v` | SoC wrapper used in the experiment |
| `src/module/vsdbabysoc_10bit_backup.v` | 10-bit SoC wrapper backup |
| `src/module/rvmyth.tlv` | RVMYTH TL-Verilog source |
| `src/module/testbench.v` | Main simulation testbench |
| `verification/dac_8bit_tb.v` | 8-bit DAC testbench |
| `verification/dac_6bit_tb.v` | 6-bit DAC testbench |
| `verification/compare_dac.py` | Python RMS error comparison script |

Supporting RTL, PLL, library and required project files are included in `src/`.

## 4. Simulation Inputs and Outputs

### 4.1 Tools Used

| Tool | Purpose |
|---|---|
| Verilog | Hardware description |
| Icarus Verilog | RTL simulation |
| VVP | Simulation execution |
| GTKWave | Waveform visualization |
| Python | Output error analysis |
| GitHub | Source code and documentation |

### 4.2 Simulation Inputs

- Reference voltage: 0 V to 3.3 V.
- 8-bit input codes: 0, 1, 128, 255.
- 6-bit input codes: 0, 1, 32, 63.
- Delay between testbench input codes: 10 ns.
- Full SoC testbench: REF toggles every 100 ns and VCO_IN every 41.665 ns.
- Full SoC simulation runs for 600 iterations.

### 4.3 Simulation Commands

Run the standalone simulations from the verification directory.

**8-bit DAC:**

```bash
iverilog -g2012 -s dac_8bit_tb -o dac_8bit_test.out ../src/module/avsddac.v dac_8bit_tb.v
vvp dac_8bit_test.out
```

**6-bit DAC:**

```bash
iverilog -g2012 -s dac_6bit_tb -o dac_6bit_test.out ../src/module/avsddac_6bit.v dac_6bit_tb.v
vvp dac_6bit_test.out
```

**Output comparison:**

```bash
python3 compare_dac.py
```

Simulation output can also be saved using `tee` for documentation and debugging.

### 4.4 Simulation Waveforms

The following waveforms show the simulated behaviour of the three DAC configurations.

**10-bit DAC**

![10-bit DAC waveform](images/dac_10bit_waveform.png)

**8-bit DAC**

![8-bit DAC waveform](images/dac_8bit_waveform.png)

**6-bit DAC**

![6-bit DAC waveform](images/dac_6bit_waveform.png)

### 4.5 Error Analysis

The Python comparison script calculates the difference between the lower-resolution DAC outputs and the original 10-bit output.

**8-bit error analysis**

![8-bit error analysis](images/dac_8bit_error_analysis.png)

**DAC error comparison**

![DAC error comparison](images/dac_error_analysis.png)

### 4.6 Simulation Files and Logs

The simulation evidence and supporting files are available in the `verification/` directory.

- `verification/dac_10bit.vcd`
- `verification/dac_8bit.vcd`
- `verification/dac_6bit.vcd`
- `verification/dac_8bit_simulation.log`
- `verification/dac_6bit_simulation.log`
- `verification/dac_comparison.log`
- `verification/dac_8bit_tb.v`
- `verification/dac_6bit_tb.v`
- `verification/compare_dac.py`
- `verification/dac_6bit.gtkw`

VCD files can be opened using GTKWave to inspect the recorded simulation signals.

The full SoC pre-synthesis simulation includes REF, CLK, reset, RV_TO_DAC[9:0] and OUT.

## 5. Measured Results and Analysis

The output comparison was performed using 490 matched simulation samples.

| Measurement | 8-bit vs 10-bit | 6-bit vs 10-bit |
|---|---:|---:|
| RMS output difference | 4.8893 mV | 22.7805 mV |
| Maximum absolute difference | 9.6774 mV | 48.3871 mV |

The measured RMS difference between the 6-bit and 10-bit DAC outputs was 22.7805 mV.

The theoretical 6-bit RMS quantization error was calculated as 15.1211 mV using LSB/sqrt(12).

These values represent different quantities. The theoretical formula assumes an ideal quantizer with uniformly distributed quantization error, whereas the measured result compares two actual DAC implementations.

The input codes were not uniformly distributed, and the lower-resolution implementation used truncation by discarding LSBs rather than rounding. These factors explain why the measured result differs from the ideal theoretical prediction.

## 6. Conclusion

The experiment demonstrated how DAC resolution affects analog output accuracy. The 10-bit DAC provided finer voltage steps than the 8-bit and 6-bit configurations. The measured RMS difference was 4.8893 mV for 8-bit versus 10-bit and 22.7805 mV for 6-bit versus 10-bit. The measured values differed from ideal theoretical predictions because of input-code distribution and truncation. This work provided practical experience with DAC resolution, Verilog modification, RTL simulation, waveform analysis and quantization error.

## 7. Learning Outcomes

Through this experiment, I gained practical understanding of:

- Digital-to-analog conversion and DAC resolution.
- MSB selection and LSB truncation.
- Voltage scaling and quantization error.
- Theoretical prediction versus simulation-based analysis.
- Verilog RTL modification and testbench development.
- Icarus Verilog simulation and GTKWave waveform inspection.
- Python-based simulation output comparison.
- Git and GitHub-based hardware project documentation.

## Project Repository

**GitHub:** https://github.com/jayeetaa/VSDBabySoC

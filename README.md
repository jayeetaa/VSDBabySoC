# DAC Resolution Study: 10-bit vs 8-bit vs 6-bit

## Project Overview

This project explores how reducing the resolution of a Digital-to-Analog Converter (DAC) affects its output voltage and accuracy using the VSDBabySoC platform.

A DAC converts digital binary data into an equivalent analog voltage. The number of bits determines the number of distinct digital codes that can be represented. Higher resolution provides smaller voltage steps, while lower resolution produces larger voltage steps and generally higher quantization error.

In this experiment, the original 10-bit DAC was studied and compared with modified 8-bit and 6-bit implementations.

A parameterised Verilog DAC was also developed to support all three resolutions using a configurable `WIDTH` parameter.

The work includes handwritten theoretical predictions, Verilog modifications, simulation using Icarus Verilog, waveform analysis using GTKWave, and Python-based output error comparison.

## Objectives

- Understand the working principle of a Digital-to-Analog Converter.
- Study the original 10-bit DAC in VSDBabySoC.
- Compare 10-bit, 8-bit and 6-bit DAC configurations.
- Understand MSB selection and the effect of discarding LSBs.
- Calculate theoretical LSB size, maximum quantization error and RMS quantization error before simulation.
- Develop a parameterised DAC supporting different resolutions.
- Verify DAC behaviour through Verilog simulation and waveform analysis.
- Compare measured output differences with theoretical predictions.

## 1. Hand-Drawn Block Diagram / Pictorial Explanation

The following photograph shows the hand-drawn block diagram illustrating the DAC resolution study.

The original 10-bit digital input is supplied to three DAC configurations:

- **10-bit DAC:** Uses all ten input bits.
- **8-bit DAC:** Uses the upper eight bits, `RV_TO_DAC[9:2]`.
- **6-bit DAC:** Uses the upper six bits, `RV_TO_DAC[9:4]`.

The outputs are compared to understand how reducing DAC resolution affects the analog voltage.

![Hand-drawn DAC block diagram](DAC_Resolution_Study/block_diagram.jpeg)

## 2. Handwritten Predictions, Calculations and Step 4

Theoretical predictions were calculated by hand before performing the modified simulations, as required by the assignment.

### 2.1 Handwritten Predictions and Calculations

The calculations include:

- LSB voltage step size.
- Maximum quantization error (LSB/2).
- RMS quantization error (LSB/sqrt(12)).

The reference voltage range used was 0 V to 3.3 V.

![Handwritten theoretical predictions and calculations](DAC_Resolution_Study/step_3.jpeg)

### 2.2 Handwritten Step 4 Solution

The measured error between the 6-bit and 10-bit DAC outputs was compared with the theoretical RMS quantization error.

The analysis considers why the measured result differs from the ideal theoretical prediction, including input-code distribution and truncation of the least significant bits.

![Handwritten Step 4 analysis and solution](DAC_Resolution_Study/step_4.jpeg)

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

The DAC conversion scaling is adjusted according to the maximum digital code for each resolution to maintain the full-scale voltage range.

### 3.1 Parameterised DAC Implementation

A parameterised DAC module was developed in `DAC_Resolution_Study/avsddac_param.v`.

The module uses the parameter `WIDTH` to configure the input resolution and calculate the maximum digital code:

`MAX_CODE = 2^WIDTH - 1`

Three configurations are instantiated in the comparative testbench:

| DAC configuration | Parameter | Input connection |
|---|---|---|
| 10-bit | `WIDTH(10)` | `RV_TO_DAC[9:0]` |
| 8-bit | `WIDTH(8)` | `RV_TO_DAC[9:2]` |
| 6-bit | `WIDTH(6)` | `RV_TO_DAC[9:4]` |

This allows the same DAC module to be simulated at three different resolutions without maintaining three separate parameter-specific implementations.

The parameterised comparison is performed using a standalone testbench. It is separate from the original full-SoC simulation.

### 3.2 Source Code

The Verilog, TL-Verilog, testbench and Python comparison source files are included in this repository.

| Source file | Purpose |
|---|---|
| `DAC_Resolution_Study/avsddac_param.v` | Parameterised DAC supporting 10-bit, 8-bit and 6-bit configurations |
| `src/module/avsddac.v` | 10-bit DAC implementation used by the SoC |
| `DAC_Resolution_Study/avsddac_8bit.v` | Standalone 8-bit DAC implementation |
| `DAC_Resolution_Study/avsddac_6bit.v` | 6-bit DAC implementation |
| `DAC_Resolution_Study/avsddac_6bit_round.v` | Standalone rounded 6-bit DAC implementation |
| `DAC_Resolution_Study/original_avsddac.v` | Original 10-bit DAC implementation |
| `src/module/vsdbabysoc.v` | SoC wrapper used in the experiment |
| `src/module/vsdbabysoc_10bit_backup.v` | 10-bit SoC wrapper backup |
| `src/module/rvmyth.tlv` | RVMYTH TL-Verilog source |
| `src/module/testbench.v` | Main simulation testbench |
| `DAC_Resolution_Study/dac_param_tb.v` | Comparative testbench for the parameterised DAC |
| `DAC_Resolution_Study/dac_8bit_tb.v` | 8-bit DAC testbench |
| `DAC_Resolution_Study/dac_6bit_tb.v` | 6-bit DAC testbench |
| `DAC_Resolution_Study/dac_6bit_round_tb.v` | Exhaustive 1024-code rounding testbench |
| `DAC_Resolution_Study/compare_dac.py` | Recorded SoC VCD comparison: mean, RMS and maximum error |
| `DAC_Resolution_Study/error_decomposition.py` | Exhaustive 1024-code quantization and scaling error analysis |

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
| Git and GitHub | Source code management and documentation |

### 4.2 Simulation Inputs

- Reference voltage: 0 V to 3.3 V.
- 8-bit input codes: 0, 1, 128, 255.
- 6-bit input codes: 0, 1, 32, 63.
- Delay between standalone testbench input codes: 10 ns.
- Parameterised comparison testbench input codes: 0, 1, 16, 256, 512 and 1023.
- Parameterised comparison testbench reference voltage: 0 V to 3.3 V.
- Full SoC testbench: REF toggles every 100 ns and VCO_IN every 41.665 ns.
- Full SoC simulation runs for 600 iterations.

### 4.3 Simulation Commands

Run all DAC-specific commands below from the repository root.

**8-bit DAC:**
`iverilog -g2012 -s dac_8bit_tb -o DAC_Resolution_Study/dac_8bit_test.out DAC_Resolution_Study/avsddac_8bit.v DAC_Resolution_Study/dac_8bit_tb.v`
`vvp DAC_Resolution_Study/dac_8bit_test.out`

**6-bit DAC:**
`iverilog -g2012 -s dac_6bit_tb -o DAC_Resolution_Study/dac_6bit_test.out DAC_Resolution_Study/avsddac_6bit.v DAC_Resolution_Study/dac_6bit_tb.v`
`vvp DAC_Resolution_Study/dac_6bit_test.out`

**Python comparison of recorded SoC samples:**
`python3 DAC_Resolution_Study/compare_dac.py`

**Parameterized DAC comparison:**
`iverilog -g2012 -s dac_param_tb -o DAC_Resolution_Study/dac_param_test.out DAC_Resolution_Study/avsddac_param.v DAC_Resolution_Study/dac_param_tb.v`
`vvp DAC_Resolution_Study/dac_param_test.out`
`gtkwave DAC_Resolution_Study/dac_param.vcd`

**Exhaustive 6-bit rounding simulation:**
`iverilog -g2012 -s dac_6bit_round_tb -o DAC_Resolution_Study/dac_6bit_round_test.out DAC_Resolution_Study/avsddac_6bit_round.v DAC_Resolution_Study/dac_6bit_round_tb.v`
`vvp DAC_Resolution_Study/dac_6bit_round_test.out`
`gtkwave DAC_Resolution_Study/dac_6bit_round.vcd`

All DAC-specific simulation outputs are stored in `DAC_Resolution_Study/`.

**Full SoC pre-synthesis simulation:**

Run from the repository root. Generated TL-Verilog files must already exist in `output/compiled_tlv/`.

```bash
mkdir -p output/pre_synth_sim
iverilog -g2012 -o output/pre_synth_sim/pre_synth_sim.out -DPRE_SYNTH_SIM src/module/testbench.v -I src/include -I src/module -I output/compiled_tlv
cd output/pre_synth_sim
./pre_synth_sim.out
```

The full SoC pre-synthesis simulation completed successfully on 7 December 2026 using the 10-bit DAC and the `RV_TO_DAC[9:0]` connection. It generated `pre_synth_sim.vcd` in `output/pre_synth_sim/`.

The captured full SoC baseline waveform below shows the required REF, CLK, reset, RV_TO_DAC[9:0] and OUT signals.

![Full SoC pre-synthesis baseline waveform](DAC_Resolution_Study/full_soc_baseline_waveform.png)

The VCD waveform file is also included at `output/pre_synth_sim/pre_synth_sim.vcd` for independent GTKWave inspection.

This verifies the pre-synthesis simulation flow only. Post-synthesis simulation and physical-design verification have not been completed.

### 4.4 Simulation Waveforms

The following waveforms show the simulated behaviour of the DAC configurations.

**10-bit DAC**

![10-bit DAC waveform](DAC_Resolution_Study/dac_10bit_waveform.png)

**8-bit DAC**

![8-bit DAC waveform](DAC_Resolution_Study/dac_8bit_waveform.png)

**6-bit DAC**

![6-bit DAC waveform](DAC_Resolution_Study/dac_6bit_waveform.png)

**Parameterised DAC comparison: 10-bit, 8-bit and 6-bit**

![Parameterized DAC comparison waveform](DAC_Resolution_Study/dac_parameterized_waveform.png)

### 4.5 Error Analysis

The Python comparison script calculates the output differences between the lower-resolution DAC implementations and the original 10-bit output.

**8-bit error analysis**

![8-bit error analysis](DAC_Resolution_Study/dac_8bit_error_analysis.png)

**DAC error comparison**

![DAC error comparison](DAC_Resolution_Study/dac_error_analysis.png)

### 4.6 Parameterised DAC Simulation Results

The parameterised testbench was simulated using a 0 V to 3.3 V reference range.

| Input code (decimal) | 10-bit output (V) | 8-bit output (V) | 6-bit output (V) |
|---:|---:|---:|---:|
| 0 | 0.000000 | 0.000000 | 0.000000 |
| 1 | 0.003226 | 0.000000 | 0.000000 |
| 16 | 0.051613 | 0.051765 | 0.052381 |
| 256 | 0.825806 | 0.828235 | 0.838095 |
| 512 | 1.651613 | 1.656471 | 1.676190 |
| 1023 | 3.300000 | 3.300000 | 3.300000 |

The results demonstrate that all three configurations reach the same full-scale voltage while producing different intermediate output voltages due to their different resolutions.

### 4.7 Simulation Files and Logs

All DAC-specific simulation evidence, testbenches, analysis scripts and supporting files are grouped in the `DAC_Resolution_Study/` directory.

- `DAC_Resolution_Study/dac_param.vcd`
- `DAC_Resolution_Study/dac_10bit.vcd`
- `DAC_Resolution_Study/dac_8bit.vcd`
- `DAC_Resolution_Study/dac_6bit.vcd`
- `DAC_Resolution_Study/dac_8bit_simulation.log`
- `DAC_Resolution_Study/dac_6bit_simulation.log`
- `DAC_Resolution_Study/dac_comparison.log`
- `DAC_Resolution_Study/dac_param_tb.v`
- `DAC_Resolution_Study/dac_8bit_tb.v`
- `DAC_Resolution_Study/dac_6bit_tb.v`
- `DAC_Resolution_Study/dac_6bit_round_tb.v`
- `DAC_Resolution_Study/dac_6bit_round.csv`
- `DAC_Resolution_Study/dac_6bit_round.vcd`
- `DAC_Resolution_Study/avsddac_6bit_round.v`
- `DAC_Resolution_Study/compare_dac.py`
- `DAC_Resolution_Study/error_decomposition.py`
- `DAC_Resolution_Study/dac_6bit.gtkw`

VCD files can be opened using GTKWave to inspect the recorded simulation signals.

The full SoC pre-synthesis simulation includes REF, CLK, reset, RV_TO_DAC[9:0] and OUT.

## 5. Measured Results and Analysis

Two separate experiments were performed. The first used recorded SoC simulation samples. The second used an exhaustive sweep of all 1024 possible 10-bit input codes with a standalone rounding testbench.

### 5.1 Recorded SoC Simulation: 490 Samples

The original 6-bit and 10-bit DAC outputs were compared using 490 matched simulation samples.

| Measurement | 8-bit vs 10-bit | 6-bit vs 10-bit |
|---|---:|---:|
| RMS output difference | 4.8893 mV | 22.780515 mV |
| Maximum absolute difference | 9.6774 mV | 48.387097 mV |
| Mean signed error | Not calculated | -8.116242 mV |

For the 6-bit comparison, signed error is defined as the 6-bit output minus the 10-bit output. The measured mean signed error was -8.116242 mV and the RMS error was 22.780515 mV.

The comparison contained 490 matched samples and 45 unique input codes. The error distribution was 148 positive, 336 negative and 6 zero samples. These codes were not uniformly distributed across the 10-bit input range. Therefore, this measurement represents the actual recorded program activity, not an exhaustive DAC input sweep.

The existing 6-bit implementation selects `D[9:4]` and divides the selected code by 63. This differs from mathematically scaling the 10-bit input to a 6-bit code. Consequently, the measured error includes both quantization and scaling effects.

### 5.2 Quantitative Comparison of Quantization Methods

To investigate quantization and rounding separately, three methods were evaluated against the ideal 10-bit output for every input code from 0 to 1023.

The methods were:

- **Existing bit-slicing:** `q = D >> 4`
- **Scaled floor truncation:** `q = floor(D * 63 / 1023)`
- **Scaled rounding:** `q = floor(D * 63 / 1023 + 0.5)`

The output voltage for each 6-bit code was calculated using:

\[
V_{out}=3.3\frac{q}{63}
\]

The exhaustive comparison produced the following results.

| Method | Mean signed error | RMS error | Maximum absolute error |
|---|---:|---:|---:|
| Existing bit-slicing | approximately 0 mV | 20.553030 mV | 48.387097 mV |
| Scaled floor truncation | -26.088170 mV | 30.160896 mV | 52.227343 mV |
| Scaled rounding | approximately 0 mV | 15.113628 mV | 26.113671 mV |

**Separating quantization and scaling in the existing bit-sliced implementation**

The existing implementation takes `q = floor(D/16)` and converts that code using the 6-bit full-scale denominator of 63. Its error can be separated algebraically into two components by introducing an intermediate voltage:

\[
V_{intermediate}=3.3\frac{D}{1008}
\]

The quantization component is:

\[
E_q=3.3\left(\frac{q}{63}-\frac{D}{1008}\right)
\]

The scaling component is:

\[
E_s=3.3\left(\frac{D}{1008}-\frac{D}{1023}\right)
\]

Therefore:

\[
E_{total}=E_q+E_s=V_{6bit}-V_{10bit}
\]

The exhaustive 1024-code analysis produced:

| Error component | Mean signed error | RMS error | Maximum absolute error |
|---|---:|---:|---:|
| Quantization component | -24.553571 mV | 28.820682 mV | 49.107143 mV |
| Scaling component | +24.553571 mV | 28.358950 mV | 49.107143 mV |
| Combined error | approximately 0 mV | 20.553030 mV | 48.387097 mV |

The intermediate voltage is an algebraic reference used only to separate the two contributions; it is not an additional physical DAC implementation. The negative mean of the quantization component is cancelled by the positive mean of the scaling component. This explains why the combined mean error is approximately zero even though the individual components have substantial non-zero mean errors. Their RMS values do not simply cancel because the two error components are correlated.

For example, at input code 512:

- Ideal 10-bit output: 1.651613 V
- Existing bit-sliced 6-bit output: 1.676190 V
- Difference: +24.577573 mV

At this code, the quantization component is zero and the difference is due to scaling.

**Scaled floor truncation and rounding**

The scaled floor method produces a negative error because the quantized output is less than or equal to the ideal output. Its measured mean error is close to negative half an LSB.

Rounding selects the nearest 6-bit output level. Its positive and negative errors are approximately balanced, giving a mean error close to zero.

### 5.3 Theoretical and Measured RMS Error

For a 6-bit DAC with a 0 V to 3.3 V reference range:

\[
LSB=\frac{3.3}{2^6-1}
=\frac{3.3}{63}
=52.380952\text{ mV}
\]

For an ideal uniformly distributed rounding error:

\[
E_{RMS}=\frac{LSB}{\sqrt{12}}
\]

\[
E_{RMS}=\frac{52.380952}{\sqrt{12}}
=15.121078\text{ mV}
\]

The measured RMS error from the exhaustive rounded-DAC simulation was 15.113628 mV. This closely matches the theoretical prediction.

For floor truncation, the error is one-sided. Under an idealized model in which the truncation error is uniformly distributed between zero and one LSB in magnitude, its RMS prediction is:

\[
E_{RMS}\approx\frac{LSB}{\sqrt{3}}
=30.242157\text{ mV}
\]

The theoretical mean signed error under this model is approximately:

\[
E_{mean}\approx-\frac{LSB}{2}
=-26.190476\text{ mV}
\]

The exhaustive scaled-floor simulation measured an RMS error of 30.160896 mV and a mean signed error of -26.088170 mV. These values are close to the idealized predictions, but are not expected to be exactly equal because the actual finite input-code mapping does not produce a perfectly continuous uniform error distribution.

The `LSB/sqrt(12)` formula should therefore not automatically be applied to a truncating DAC. It models a zero-mean, uniformly distributed quantization error and is a better approximation for rounding than for one-sided floor truncation.

### 5.4 Rounding Simulation

A separate Verilog module, `avsddac_6bit_round.v`, was created without modifying the main 10-bit SoC DAC.

The testbench swept all 1024 possible input codes and recorded the ideal voltage, rounded output voltage, and error in a CSV file.

| Measurement | Rounded 6-bit DAC |
|---|---:|
| Number of input codes | 1024 |
| Mean signed error | approximately 0 mV |
| RMS error | 15.113628 mV |
| Standard deviation | 15.113628 mV |
| Maximum absolute error | 26.113671 mV |
| Positive / negative / zero errors | 510 / 510 / 4 |

The exhaustive simulation confirms that rounding significantly reduces the quantization error compared with scaled floor truncation.

The 490-sample SoC experiment and the 1024-code standalone experiment use different input distributions and are reported separately.

### 5.5 Simulation Evidence

The following screenshots provide terminal evidence of the DAC experiments.

**Recorded SoC simulation comparison (490 matched samples):**

![DAC SoC Comparison](DAC_Resolution_Study/DAC_SoC_Comparison.png)

**Exhaustive 6-bit rounding simulation (all 1024 input codes):**

![DAC Exhaustive Rounding](DAC_Resolution_Study/DAC_Exhaustive_Rounding.png)

## 6. Conclusion

This experiment demonstrated how DAC resolution and quantization method affect analog output accuracy.

The 10-bit DAC provides finer voltage steps than the 8-bit and 6-bit DAC configurations. In the recorded SoC simulation, the measured RMS difference between the 6-bit and 10-bit outputs was 22.780515 mV over 490 matched samples.

A separate exhaustive comparison of all 1024 input codes showed that scaled floor truncation produces a negative mean error and an RMS error of 30.160896 mV. Rounding reduced the RMS error to 15.113628 mV, closely matching the theoretical prediction of 15.121078 mV.

The experiment also demonstrated that the input-code distribution matters when interpreting measured error. A short CPU-generated sequence containing only 45 unique codes should not be treated as a uniform input sweep.

The parameterised DAC implementation demonstrated configurable DAC resolution, while the additional rounding implementation demonstrated how rounding can improve quantization accuracy.

The full SoC pre-synthesis simulation was completed. The standalone rounding experiment was also completed using Icarus Verilog. Post-synthesis simulation and physical-design verification have not been completed.

## 7. Learning Outcomes

Through this experiment, I gained practical understanding of:

- Digital-to-analog conversion and DAC resolution.
- MSB selection and LSB truncation.
- Quantization error comparison using truncation and rounding.
- Voltage scaling and quantization error.
- Parameterised Verilog design.
- Theoretical prediction versus simulation-based analysis.
- Verilog RTL modification and testbench development.
- Icarus Verilog simulation and GTKWave waveform inspection.
- Python-based simulation output comparison.
- Git and GitHub-based hardware project documentation.

## Project Repository

**GitHub:** https://github.com/jayeetaa/VSDBabySoC

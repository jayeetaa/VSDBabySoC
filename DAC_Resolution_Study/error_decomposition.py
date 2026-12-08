import csv
import math

VREF = 3.3
MAX_10BIT = 1023
MAX_6BIT = 63

quantization_errors = []
scaling_errors = []
combined_errors = []

for d in range(1024):
    q = d // 16

    ideal = VREF * d / MAX_10BIT
    bit_sliced = VREF * q / MAX_6BIT

    # Intermediate ideal scaling to isolate the two components.
    intermediate = VREF * d / 1008

    quantization_errors.append(
        VREF * (q / MAX_6BIT - d / 1008)
    )

    scaling_errors.append(
        intermediate - ideal
    )

    combined_errors.append(
        bit_sliced - ideal
    )


def calculate(values):
    mean = sum(values) / len(values)
    rms = math.sqrt(sum(x * x for x in values) / len(values))
    maximum = max(abs(x) for x in values)
    return mean, rms, maximum


print("===== ORIGINAL 6-BIT BIT-SLICED DAC =====")
print("Input codes:", len(combined_errors))

for name, values in [
    ("Quantization component", quantization_errors),
    ("Scaling component", scaling_errors),
    ("Combined error", combined_errors),
]:
    mean, rms, maximum = calculate(values)

    print(f"\n{name}")
    print(f"Mean signed error: {mean * 1000:.9f} mV")
    print(f"RMS error:         {rms * 1000:.9f} mV")
    print(f"Maximum absolute:  {maximum * 1000:.9f} mV")

print("\n===== CODE 512 =====")
d = 512
ideal = VREF * d / MAX_10BIT
q = d // 16
actual = VREF * q / MAX_6BIT

print(f"10-bit output: {ideal:.9f} V")
print(f"6-bit output:  {actual:.9f} V")
print(f"Difference:    {(actual - ideal) * 1000:.9f} mV")

print("\n===== ROUNDING CSV VERIFICATION =====")

errors = []

with open("DAC_Resolution_Study/dac_6bit_round.csv", newline="") as f:
    for row in csv.DictReader(f):
        errors.append(float(row["error_V"]))

mean, rms, maximum = calculate(errors)

print("Input samples:", len(errors))
print(f"Mean signed error: {mean * 1000:.9f} mV")
print(f"RMS error:         {rms * 1000:.9f} mV")
print(f"Maximum absolute:  {maximum * 1000:.9f} mV")

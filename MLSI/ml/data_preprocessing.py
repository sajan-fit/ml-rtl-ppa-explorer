
import pandas as pd
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

input_file = ROOT / "dataset" / "circuit_data.csv"
output_file = ROOT / "dataset" / "cleaned_data.csv"

data = pd.read_csv(input_file)

print("Original Dataset:")
print(data)

required_columns = [
    "circuit",
    "bit_width",
    "gates",
    "area",
    "delay",
    "power"
]

missing_columns = set(required_columns) - set(data.columns)

if missing_columns:
    raise ValueError(f"Missing columns: {missing_columns}")

data = data.drop_duplicates()
data = data.dropna(subset=required_columns)

data["circuit"] = data["circuit"].str.upper()

data = data[
    data["circuit"].isin(["RCA", "CLA", "CSLA"])
]

for column in ["bit_width", "gates", "area", "delay", "power"]:
    data[column] = pd.to_numeric(data[column], errors="coerce")

data = data.dropna(subset=required_columns)

data.to_csv(output_file, index=False)

print("\nCleaned Dataset:")
print(data)

print("\nDataset saved successfully!")
print(output_file)

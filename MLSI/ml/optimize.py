
import joblib
import pandas as pd

from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA_FILE = ROOT / "dataset" / "cleaned_data.csv"
MODEL_DIR = ROOT / "models"

data = pd.read_csv(DATA_FILE)

bit_width = int(input("Enter bit width to optimize: "))

candidates = data[data["bit_width"] == bit_width].copy()

if candidates.empty:
    raise ValueError("No dataset entries for this bit width.")

features = candidates[["circuit", "bit_width", "gates"]]

for target in ["area", "delay", "power"]:
    model = joblib.load(MODEL_DIR / f"{target}_model.pkl")
    candidates[f"predicted_{target}"] = model.predict(features)

# Normalize the three metrics so they can be combined.
metrics = ["predicted_area", "predicted_delay", "predicted_power"]

for metric in metrics:
    minimum = candidates[metric].min()
    maximum = candidates[metric].max()

    if maximum == minimum:
        candidates[f"{metric}_score"] = 0.0
    else:
        candidates[f"{metric}_score"] = (
            (candidates[metric] - minimum) / (maximum - minimum)
        )

# Equal importance for area, delay and power.
candidates["total_score"] = (
    candidates["predicted_area_score"] +
    candidates["predicted_delay_score"] +
    candidates["predicted_power_score"]
) / 3

candidates = candidates.sort_values("total_score")

print("\nPPA Comparison:")
print(candidates[
    [
        "circuit",
        "gates",
        "predicted_area",
        "predicted_delay",
        "predicted_power",
        "total_score"
    ]
].to_string(index=False))

best = candidates.iloc[0]

print("\nRecommended Architecture:", best["circuit"])
print("Predicted Area:", round(best["predicted_area"], 2))
print("Predicted Delay:", round(best["predicted_delay"], 2))
print("Predicted Power:", round(best["predicted_power"], 2))

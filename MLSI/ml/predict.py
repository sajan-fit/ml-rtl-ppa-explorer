
import joblib
import pandas as pd

from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MODEL_DIR = ROOT / "models"

circuit = input("Enter circuit (RCA / CLA / CSLA): ").upper()
bit_width = int(input("Enter bit width: "))
gates = int(input("Enter gate count: "))

if circuit not in ["RCA", "CLA", "CSLA"]:
    raise ValueError("Circuit must be RCA, CLA, or CSLA")

input_data = pd.DataFrame([{
    "circuit": circuit,
    "bit_width": bit_width,
    "gates": gates
}])

for target in ["area", "delay", "power"]:

    model_path = MODEL_DIR / f"{target}_model.pkl"

    model = joblib.load(model_path)

    prediction = model.predict(input_data)[0]

    print(f"Predicted {target}: {prediction:.2f}")

print("\nPrediction completed!")


import pandas as pd
import joblib

from pathlib import Path
from sklearn.compose import ColumnTransformer
from sklearn.preprocessing import OneHotEncoder
from sklearn.pipeline import Pipeline
from sklearn.ensemble import RandomForestRegressor
from sklearn.model_selection import train_test_split
from sklearn.metrics import mean_absolute_error, r2_score

ROOT = Path(__file__).resolve().parent.parent

data_file = ROOT / "dataset" / "cleaned_data.csv"
model_dir = ROOT / "models"

model_dir.mkdir(exist_ok=True)

data = pd.read_csv(data_file)

features = ["circuit", "bit_width", "gates"]
targets = ["area", "delay", "power"]

X = data[features]

preprocessor = ColumnTransformer(
    transformers=[
        ("circuit_encoder",
         OneHotEncoder(handle_unknown="ignore"),
         ["circuit"])
    ],
    remainder="passthrough"
)

for target in targets:

    y = data[target]

    X_train, X_test, y_train, y_test = train_test_split(
        X,
        y,
        test_size=0.25,
        random_state=42
    )

    pipeline = Pipeline([
        ("preprocessor", preprocessor),
        ("model", RandomForestRegressor(
            n_estimators=100,
            random_state=42
        ))
    ])

    pipeline.fit(X_train, y_train)

    predictions = pipeline.predict(X_test)

    mae = mean_absolute_error(y_test, predictions)

    print(f"\nTarget: {target}")
    print(f"MAE: {mae:.3f}")

    if len(y_test) > 1:
        print(f"R2 Score: {r2_score(y_test, predictions):.3f}")

    model_path = model_dir / f"{target}_model.pkl"

    joblib.dump(pipeline, model_path)

    print(f"Saved: {model_path}")

print("\nAll models trained successfully!")

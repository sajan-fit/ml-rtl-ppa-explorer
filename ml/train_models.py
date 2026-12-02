import pandas as pd
import numpy as np
import json

from pathlib import Path
from sklearn.model_selection import LeaveOneOut, cross_val_predict
from sklearn.compose import ColumnTransformer
from sklearn.preprocessing import OneHotEncoder, StandardScaler
from sklearn.pipeline import Pipeline
from sklearn.impute import SimpleImputer
from sklearn.linear_model import LinearRegression
from sklearn.tree import DecisionTreeRegressor
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score

DATA = Path("dataset/processed/sky130_ml_dataset.csv")
RESULTS = Path("ml/results")
RESULTS.mkdir(parents=True, exist_ok=True)

df = pd.read_csv(DATA)

# Input features available from RTL configuration
features = ["adder", "width", "block_size"]
targets = ["area_um2", "critical_delay_ns"]

X = df[features].copy()
X["block_size"] = X["block_size"].astype(str)

models = {
    "Linear Regression": LinearRegression(),
    "Decision Tree": DecisionTreeRegressor(
        max_depth=3, random_state=42
    ),
    "Random Forest": RandomForestRegressor(
        n_estimators=100,
        max_depth=3,
        random_state=42
    )
}

preprocessor = ColumnTransformer([
    ("categorical", OneHotEncoder(handle_unknown="ignore"),
     ["adder", "block_size"]),
    ("numeric", StandardScaler(), ["width"])
])

loo = LeaveOneOut()
all_results = []
metrics_results = []

for target in targets:
    y = df[target].values

    print(f"\n===== PREDICTION TARGET: {target} =====")

    for name, model in models.items():
        pipeline = Pipeline([
            ("preprocessor", preprocessor),
            ("model", model)
        ])

        predictions = cross_val_predict(
            pipeline, X, y, cv=loo
        )

        mae = mean_absolute_error(y, predictions)
        rmse = np.sqrt(mean_squared_error(y, predictions))

        # R2 is descriptive only with this tiny dataset
        r2 = r2_score(y, predictions)

        print(
            f"{name}: MAE={mae:.4f}, "
            f"RMSE={rmse:.4f}, R2={r2:.4f}"
        )

        metrics_results.append({
            "target": target,
            "model": name,
            "MAE": mae,
            "RMSE": rmse,
            "R2": r2,
            "configurations": len(df)
        })

        for actual, predicted in zip(y, predictions):
            all_results.append({
                "target": target,
                "model": name,
                "actual": actual,
                "predicted": predicted
            })

result_df = pd.DataFrame(all_results)
result_df.to_csv(
    RESULTS / "loocv_predictions.csv", index=False
)

print("\nSaved:", RESULTS / "loocv_predictions.csv")
print(f"\nNOTE: {len(df)} design configurations are available.")
print("Results are preliminary proof-of-concept estimates.")

metrics_df = pd.DataFrame(metrics_results)
metrics_df.to_csv(RESULTS / "model_metrics.csv", index=False)
print("\nSaved:", RESULTS / "model_metrics.csv")

import pandas as pd
import matplotlib.pyplot as plt
from pathlib import Path

data = pd.read_csv("ml/results/loocv_predictions.csv")

targets = ["area_um2", "critical_delay_ns"]
models = ["Linear Regression", "Decision Tree", "Random Forest"]

fig, axes = plt.subplots(2, 3, figsize=(15, 9))

for i, target in enumerate(targets):
    for j, model in enumerate(models):
        ax = axes[i, j]

        subset = data[
            (data["target"] == target) &
            (data["model"] == model)
        ]

        actual = subset["actual"]
        predicted = subset["predicted"]

        ax.scatter(actual, predicted)

        low = min(actual.min(), predicted.min())
        high = max(actual.max(), predicted.max())

        ax.plot([low, high], [low, high], linestyle="--")

        ax.set_title(f"{target}\n{model}")
        ax.set_xlabel("Actual")
        ax.set_ylabel("Predicted")
        ax.grid(True)

plt.suptitle("ML PPA Prediction - Leave-One-Out Cross-Validation")
plt.tight_layout()

output = Path("ml/plots/loocv_actual_vs_predicted.png")
plt.savefig(output, dpi=300, bbox_inches="tight")

print("Graph saved:", output)

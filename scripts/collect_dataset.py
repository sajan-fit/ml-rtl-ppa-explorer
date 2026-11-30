
import json
import csv
from pathlib import Path
from collections import Counter

BASE = Path(__file__).resolve().parent.parent
RAW = BASE / "dataset" / "raw"
OUTPUT = BASE / "dataset" / "processed" / "rtl_dataset.csv"

DESIGNS = {
    "rca": {"architecture": "Ripple Carry Adder", "width": 8},
    "cla": {"architecture": "Carry Lookahead Adder", "width": 8},
    "csla": {"architecture": "Carry Select Adder", "width": 8},
}

rows = []

for design, info in DESIGNS.items():
    json_file = RAW / f"{design}_baseline.json"

    if not json_file.exists():
        print(f"Missing: {json_file}")
        continue

    data = json.loads(json_file.read_text())
    modules = data.get("modules", {})

    if design not in modules:
        print(f"Top module '{design}' not found in {json_file}")
        continue

    cells = modules[design].get("cells", {})
    counts = Counter(cell["type"] for cell in cells.values())

    row = {
        "design": design,
        "architecture": info["architecture"],
        "width": info["width"],
        "total_cells": len(cells),
    }

    for cell_type, count in counts.items():
        row[f"cell_{cell_type}"] = count

    rows.append(row)
    print(f"Collected {design}: {len(cells)} cells")

if rows:
    all_columns = sorted(set().union(*(row.keys() for row in rows)))

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)

    with OUTPUT.open("w", newline="") as file:
        writer = csv.DictWriter(file, fieldnames=all_columns)
        writer.writeheader()
        writer.writerows(rows)

    print(f"\nDataset created: {OUTPUT}")
else:
    print("No dataset rows collected. Check baseline JSON files.")

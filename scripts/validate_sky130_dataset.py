import csv
from pathlib import Path
from collections import Counter

path = Path("dataset/processed/sky130_ml_dataset.csv")

with open(path, newline="") as f:
    reader = csv.DictReader(f)
    rows = list(reader)
    fields = reader.fieldnames

print("===== DATASET VALIDATION =====")

print("Rows:", len(rows))
print("Columns:", len(fields))

keys = [
    (r["adder"], r["width"], r["block_size"])
    for r in rows
]

print("Unique configurations:", len(set(keys)))

assert len(rows) == len(set(keys)), "Duplicate configurations found!"

for r in rows:
    assert r["area_um2"], "Missing area"
    assert r["critical_delay_ns"], "Missing delay"
    assert r["worst_slack_ns"], "Missing slack"

    cell_sum = sum(
        int(r[col] or 0)
        for col in fields
        if col.startswith("cell_")
    )

    assert cell_sum == int(r["mapped_cells"]), (
        f"Cell count mismatch: {r['adder']} {r['width']} "
        f"{r['block_size']}"
    )

print("Missing target values: 0")
print("Duplicate configurations: 0")
print("Mapped cell count checks: PASS")
print("Overall validation: PASS")

import csv
import re
from pathlib import Path
from collections import Counter

ROOT = Path(".")
NETLIST_DIR = ROOT / "synthesis/sky130"
PPA_FILE = ROOT / "reports/sky130/ppa_summary.csv"
OUTPUT = ROOT / "dataset/processed/sky130_ml_dataset.csv"

netlists = {
    ("RCA", "8", "NA"): "rca_mapped.v",
    ("CLA", "8", "NA"): "cla_mapped.v",
    ("CSLA", "8", "4"): "csla_mapped.v",
    ("CSLA", "8", "2"): "csla8_b2_mapped.v",
    ("CSLA", "8", "8"): "csla8_b8_mapped.v",
    ("RCA", "16", "NA"): "rca16_mapped.v",
    ("CLA", "16", "NA"): "cla16_mapped.v",
    ("CSLA", "16", "4"): "csla16_b4_mapped.v",
    ("CSLA", "16", "8"): "csla16_b8_mapped.v",
    ("CSLA", "16", "2"): "csla16_b2_mapped.v",
}

rows = []
all_cell_types = set()

with open(PPA_FILE, newline="") as f:
    ppa_rows = list(csv.DictReader(f))

for ppa in ppa_rows:
    key = (ppa["adder"], ppa["width"], ppa["block_size"])
    filename = netlists[key]
    netlist_path = NETLIST_DIR / filename

    source = netlist_path.read_text()

    cells = Counter(
        re.findall(r"sky130_fd_sc_hd__[A-Za-z0-9_]+", source)
    )

    total = sum(cells.values())
    expected = int(ppa["mapped_cells"])

    if total != expected:
        raise ValueError(
            f"{filename}: found {total} cells, expected {expected}"
        )

    all_cell_types.update(cells.keys())

    row = {
        "adder": ppa["adder"],
        "width": int(ppa["width"]),
        "block_size": ppa["block_size"],
        "mapped_cells": total,
        "area_um2": float(ppa["area_um2"]),
        "critical_delay_ns": float(ppa["critical_delay_ns"]),
        "worst_slack_ns": float(ppa["worst_slack_ns"]),
    }

    row.update({
        f"cell_{cell}": count
        for cell, count in cells.items()
    })

    rows.append(row)

cell_features = sorted(all_cell_types)

fields = [
    "adder",
    "width",
    "block_size",
    "mapped_cells",
    "area_um2",
    "critical_delay_ns",
    "worst_slack_ns",
] + [f"cell_{cell}" for cell in cell_features]

OUTPUT.parent.mkdir(parents=True, exist_ok=True)

with open(OUTPUT, "w", newline="") as f:
    writer = csv.DictWriter(f, fieldnames=fields)
    writer.writeheader()
    writer.writerows(rows)

print("SKY130 dataset generated successfully!")
print("Output:", OUTPUT)
print("Design configurations:", len(rows))
print("Cell-type features:", len(cell_features))
print("Total columns:", len(fields))

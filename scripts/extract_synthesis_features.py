
import json
import csv
from pathlib import Path
from collections import Counter

BASE = Path("synthesis/generic_comparison")
DESIGNS = ["rca", "cla", "csla"]

rows = []

for design in DESIGNS:
    json_file = BASE / f"{design}.json"

    with open(json_file) as f:
        data = json.load(f)

    module = data["modules"][design]
    cells = module.get("cells", {})

    cell_counts = Counter(
        cell["type"] for cell in cells.values()
    )

    row = {
        "design": design.upper(),
        "generic_cell_count": len(cells),
        "wire_bits": sum(
            len(net["bits"])
            for net in module.get("netnames", {}).values()
        ),
    }

    row.update(cell_counts)
    rows.append(row)

all_features = sorted({
    key
    for row in rows
    for key in row
    if key not in ("design", "generic_cell_count", "wire_bits")
})

fields = [
    "design",
    "generic_cell_count",
    "wire_bits"
] + all_features

output = BASE / "synthesis_features.csv"

with open(output, "w", newline="") as f:
    writer = csv.DictWriter(f, fieldnames=fields)
    writer.writeheader()

    for row in rows:
        writer.writerow(row)

print("Feature extraction completed!")
print("Output:", output)

for row in rows:
    print(
        row["design"],
        "Cells:", row["generic_cell_count"],
        "Wire bits:", row["wire_bits"]
    )

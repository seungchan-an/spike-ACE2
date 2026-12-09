"""Render the reported manuscript values as a Markdown table."""

import argparse
import csv
from pathlib import Path


def main():
    root = Path(__file__).resolve().parents[1]
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()

    comparisons = {
        "parent-cv": "Parent CV",
        "parent-delta-cv": "Parent + Delta CV",
        "delta-holdout": "Delta hold-out",
        "omicron-holdout": "Omicron hold-out",
    }
    lines = [
        "| Method | " + " | ".join(comparisons.values()) + " |",
        "| --- | ---: | ---: | ---: | ---: |",
    ]
    with (root / "data" / "table-2-mcc.csv").open(encoding="utf-8", newline="") as source:
        for row in csv.DictReader(source):
            cells = [f"{row[key + '-mean']} ± {row[key + '-sd']}" for key in comparisons]
            lines.append("| " + " | ".join([row["method"], *cells]) + " |")

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()

"""Render a panel of already aggregated Matthews correlation coefficients."""

import argparse
import csv
import math
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
from matplotlib import pyplot as plt


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()

    cells = {}
    with args.input.open(encoding="utf-8-sig", newline="") as source:
        reader = csv.DictReader(source)
        if not {"window", "augmentation", "mcc"}.issubset(reader.fieldnames or []):
            parser.error("expected CSV columns window, augmentation, mcc")
        for row in reader:
            try:
                cell = (int(row["augmentation"]), int(row["window"]))
                score = float(row["mcc"])
                if min(cell) < 1 or not -1 <= score <= 1 or cell in cells:
                    raise ValueError
            except (TypeError, ValueError):
                parser.error(f"invalid or duplicate cell on CSV line {reader.line_num}")
            cells[cell] = score

    if not cells:
        parser.error("input has no MCC values")
    augmentations = sorted({cell[0] for cell in cells})
    windows = sorted({cell[1] for cell in cells})
    matrix = [[cells.get((a, w), math.nan) for w in windows] for a in augmentations]
    fig, ax = plt.subplots(figsize=(max(4, len(windows) * 0.65),
                                    max(3, len(augmentations) * 0.55)),
                           layout="constrained")
    image = ax.imshow(matrix, cmap="Blues", vmin=min(0.5, *cells.values()), vmax=1)
    ax.set(
        xlabel="Window size",
        ylabel="Augmentation factor",
        xticks=range(len(windows)),
        xticklabels=windows,
        yticks=range(len(augmentations)),
        yticklabels=augmentations,
    )
    for row, values in enumerate(matrix):
        for col, score in enumerate(values):
            if math.isfinite(score):
                ax.text(col, row, f"{score:.3f}", ha="center", va="center",
                        color="white" if image.norm(score) > 0.56 else "black", fontsize=8)
    fig.colorbar(image, ax=ax, label="MCC")
    args.output.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(args.output, dpi=300)


if __name__ == "__main__":
    main()

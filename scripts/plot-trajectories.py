"""Plot precomputed trajectory projections or RMSD traces from a CSV."""

import argparse
import csv
import math
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
from matplotlib import pyplot as plt

def read_rows(path, columns):
    with path.open(encoding="utf-8-sig", newline="") as source:
        reader = csv.DictReader(source)
        if not set(columns).issubset(reader.fieldnames or []):
            raise ValueError(f"{path}: expected columns {', '.join(columns)}")
        rows = []
        for row in reader:
            try:
                label = row[columns[0]].strip()
                values = tuple(float(row[column]) for column in columns[1:])
                if not label or not all(math.isfinite(value) for value in values):
                    raise ValueError
            except (AttributeError, TypeError, ValueError) as error:
                raise ValueError(f"{path}:{reader.line_num}: invalid data") from error
            rows.append((label, *values))
        if not rows:
            raise ValueError(f"{path}: no data rows")
        return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind", choices=["pca", "rmsd"])
    parser.add_argument("input", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--variance", nargs=2, type=float, metavar=("PC1", "PC2"),
                        help="Percent variance explained by PC1 and PC2")
    args = parser.parse_args()
    if args.variance and (
        args.kind != "pca"
        or any(not math.isfinite(value) or value < 0 for value in args.variance)
        or sum(args.variance) > 100
    ):
        parser.error("--variance requires PCA and two nonnegative percentages totaling at most 100")

    axes = ("pc1", "pc2") if args.kind == "pca" else ("time-ps", "rmsd")
    traces = {}
    for label, order, x, y in read_rows(args.input, ("trajectory", "frame", *axes)):
        traces.setdefault(label, []).append((order, x, y))

    fig, ax = plt.subplots(figsize=(5.2, 4), layout="constrained")
    for label, points in traces.items():
        frames, x, y = zip(*sorted(points))
        if len(set(frames)) != len(frames):
            parser.error(f"duplicate frame in trajectory {label}")
        line, = ax.plot(x, y, linewidth=0.8, label=label)
        ax.scatter(x[0], y[0], s=14, color=line.get_color())

    if args.kind == "pca":
        labels = ["PC1", "PC2"]
        if args.variance:
            labels = [f"{label} ({value:g}%)" for label, value in zip(labels, args.variance)]
        ax.set(xlabel=labels[0], ylabel=labels[1])
    else:
        ax.set(xlabel="Simulation time (ps)", ylabel="RMSD (Å)")
    ax.legend(frameon=False, fontsize=7)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(args.output, dpi=300)


if __name__ == "__main__":
    main()

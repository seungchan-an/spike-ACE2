# Spike–ACE2 manuscript analysis

- **Figure 3A** · Coordinate PCA from aligned trajectories. The same workflow produces an RMSD diagnostic.
- **Figures 4F, 4G and 5C** · MCC heatmaps from saved evaluation summaries.
- **Table 2** · Benchmark comparison using the values reported in the manuscript.

The repository covers trajectory analysis and selected manuscript outputs. Model training and prediction are outside its scope.

## Setup

- Use Bash and R. Install Bio3D for trajectory analysis.
- For the heatmaps, install the Python 3.10+ dependencies with `python -m pip install -r requirements.txt`. Table 2 uses only the Python standard library.

## Figure 3A and RMSD

- Copy the example manifest to `config/trajectory-manifest.csv` and fill in the trajectory paths and frame intervals. List the reference PDB first. Resolve relative paths from the manifest directory.
- The workflow writes aligned coordinates, PCA and RMSD CSVs, and PDFs.

```sh
Rscript -e 'install.packages("bio3d", repos = "https://cloud.r-project.org")'
cp config/trajectory-manifest.example.csv config/trajectory-manifest.csv
# Fill in the manifest for the trajectories used in the analysis.
bash scripts/run-trajectory-analysis.sh config/trajectory-manifest.csv outputs/trajectory-analysis
```

## Figures 4F, 4G and 5C

- Supply saved evaluation summaries in RDS format. The filenames below are examples.
- The workflow groups saved MCC values by evaluation and panel condition, averages them by heatmap cell, and writes CSVs and PDFs.

```sh
bash scripts/run-saved-evaluation.sh outputs/saved-evaluation \
  inputs/evaluation-1.rds inputs/evaluation-2.rds
```

To plot an existing panel summary, supply a CSV with `window`, `augmentation` and `mcc` columns.

```sh
python scripts/plot-mcc-heatmap.py inputs/figure-4f.csv outputs/figure-4f.pdf
```

## Table 2

```sh
python scripts/render-table-2.py outputs/table-2.md
```

The repository includes the Table 2 source CSV. The trajectory and evaluation commands require separate inputs. Keep local inputs in `inputs/` and generated files in `outputs/`.

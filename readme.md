# Spike–ACE2 manuscript figures and tables

This repository separates the descriptive trajectory analysis in `trj.txt`
into input preparation, calculation and plotting. It also includes scripts
for summarizing existing model evaluation results and rendering manuscript
figures and Table 2.

## Setup

Run the commands from the repository root with Python 3.10 or later.

```sh
python -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

Table 2 requires only the Python standard library.

## Run the trajectory analysis in R

Install R and the Bio3D package. The trajectory scripts were checked with
R 4.5 and Bio3D 2.4.4.

```sh
Rscript -e 'install.packages("bio3d", repos = "https://cloud.r-project.org")'
cp config/trajectory-manifest.example.csv config/trajectory-manifest.csv
bash scripts/run-trajectory-analysis.sh config/trajectory-manifest.csv outputs/trajectory-analysis
```

Edit the manifest to list each trajectory and its corresponding dry PDB and
DCD. Paths are relative to the manifest or absolute. List the reference PDB
first (the parental structure in the original coordinate PCA) and include
only the trajectories intended to share the PCA basis. For Figure 3A use
the parent-clade trajectories. PDB atom order must match its own DCD.
Use the actual frame sampling interval in ps. The example uses 50 ps.

| Stage | Script | Output |
| --- | --- | --- |
| Load and align | `scripts/prepare-trajectories.r` | `aligned-trajectories.rds` |
| Calculate PCA and RMSD | `scripts/analyze-trajectories.r` | `results/coordinate-pca.csv`, `results/coordinate-pca-variance.csv`, `results/trajectory-rmsd.csv` |
| Plot in R | `scripts/plot-trajectory-analysis.r` | Figure 3A and RMSD PDFs in `figures/` |

Preparation selects C-alpha atoms from chains A–C, residues 40–1100, as
in the original R code. It matches atoms by chain, residue number and
insertion code, then aligns every frame to the reference PDB with
`bio3d::fit.xyz()`. Each stage can also be run separately.

```sh
Rscript scripts/prepare-trajectories.r config/trajectory-manifest.csv outputs/aligned-trajectories.rds
Rscript scripts/analyze-trajectories.r outputs/aligned-trajectories.rds outputs/results
Rscript scripts/plot-trajectory-analysis.r outputs/results outputs/figures
```

Analysis pools aligned coordinates with `bio3d::pca.xyz(use.svd = TRUE)`
and calculates RMSD against the first frame of each aligned trajectory
with `bio3d::rmsd()`. The first frame is assigned elapsed time 0 ps.
Frame numbers start at 1. Trajectories may have different frame counts.

## Figures 4F, 4G and 5C from saved evaluations

Use the small evaluation tables `models1_perfs.rds` and `models2_perfs.rds`
from the original analysis directory. Place copies in `inputs/` or pass the
absolute paths to the originals. The tables need `compar`, `windows`,
`iters`, `intras` and `MCC`. The legacy basenames identify saved metric tables.
The workflow requires R and the Python dependencies above.

```sh
bash scripts/run-saved-evaluation.sh outputs/saved-evaluation inputs/models1_perfs.rds inputs/models2_perfs.rds
```

| Panel | Evaluation | Saved `compar` group |
| --- | --- | --- |
| Figure 4F | Parent cross-validation | `S_single-S_multiple` |
| Figure 4G | Parent to Delta hold-out | `S_single-S_multiple-test-Delta` |
| Figure 5C | Parent and Delta to Omicron hold-out | `S_single-S_multiple-Delta-test-Omicron` |

Each group is exported separately for `intras = FALSE` (interface) and
`intras = TRUE` (with interchain interactions). The output contains six panel
candidates. Compare them with the final manuscript to confirm which
conditions appear in each panel. The source tables supplied to the command
should represent a single set of saved evaluations. Adding another archive
would give any overlapping rows extra weight. The separate
`models3_perfs.rds` archive is therefore omitted from the documented command.

The three stages are available separately:

1. `export-saved-mcc.r` copies `windows`, `iters` and `MCC` into
   `observations/` as `window`, `augmentation` and `mcc`.
2. `summarize-mcc.r` takes the arithmetic mean of the available saved MCC
   values per cell and writes `results/`. A saved row may already represent
   an average. Each saved row receives equal weight.
3. `plot-mcc-heatmap.py` renders the summaries under `figures/`.

The manuscript captions specify MCC. The legacy helper selects
`Balanced.Accuracy` in the supplied `trj.txt`, so the exported MCC panels
should be checked against the final manuscript panels before release.

## Render manuscript outputs from CSV

| Manuscript output | Script | Input |
| --- | --- | --- |
| Figure 3A, coordinate PCA | `scripts/plot-trajectories.py pca` | One row per trajectory frame with `trajectory,frame,pc1,pc2` |
| Figures 4F, 4G and 5C, MCC heatmaps | `scripts/plot-mcc-heatmap.py` | One CSV per panel with `window,augmentation,mcc` |
| Table 2, benchmark comparison | `scripts/render-table-2.py` | Reported MCC means and standard deviations in `data/table-2-mcc.csv` |
| Trajectory RMSD diagnostic from `trj.txt` | `scripts/plot-trajectories.py rmsd` | One row per trajectory frame with `trajectory,frame,time-ps,rmsd`. Supply RMSD relative to the first frame in Å. |

```sh
python scripts/render-table-2.py outputs/table-2.md
python scripts/plot-trajectories.py pca inputs/figure-3a.csv outputs/figure-3a.pdf
python scripts/plot-trajectories.py rmsd inputs/trajectory-rmsd.csv outputs/trajectory-rmsd.pdf
python scripts/plot-mcc-heatmap.py inputs/figure-4f-interface.csv outputs/figure-4f-interface.pdf
```

For Figure 3A, select the parent-clade trajectories and supply scores from
the same PCA projection. Supply the explained variance percentages with
`--variance` to include them on the axes. The renderer sorts by frame within
each trajectory and marks its first frame. For Figures 4F and 4G, run the
heatmap command once per panel using the corresponding CSV and output name.
Use the reported aggregate MCC for each grid cell. The legacy plotting helper
in `trj.txt` currently selects balanced accuracy, while the manuscript
captions specify MCC. Missing cells are drawn blank.

CSV column names and file paths in the examples are conventions introduced
by this repository. Plot exports support PDF, SVG and PNG through Matplotlib.
The manuscript and original working script are reference attachments. Input
CSVs go in `inputs/` and generated files go in `outputs/`, both ignored by Git.

## Coverage

The included data support rendering Table 2 directly. The R trajectory
workflow requires the original dry PDB/DCD files. The MCC heatmaps require
saved evaluation tables or aggregated results. The R and Python renderers export new
PDFs and do not reproduce the styling of the original PowerPoint panels.

In `trj.txt`, lines 187–229 cover trajectory loading and alignment, lines
230–340 cover coordinate PCA and RMSD, and lines 738–845 cover performance
summaries and heatmaps. Earlier MD setup commands, energy feature extraction,
infectivity model training and prediction, residue importance and mutation
candidate analysis are outside this repository's execution scope. The
remaining panels of Figures 1–6 and Table 1 are also outside its coverage.

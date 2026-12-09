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

## Summarize saved performance results

If per-run MCC values are already available, export one CSV per manuscript
panel with columns `window,augmentation,mcc`. Keep each evaluation split
and interface condition in a separate CSV. The R script computes mean MCC
per grid cell, skipping missing observations, and writes an input for the
heatmap script.

```sh
Rscript scripts/summarize-mcc.r inputs/figure-4f-interface-runs.csv outputs/figure-4f-interface.csv
python scripts/plot-mcc-heatmap.py outputs/figure-4f-interface.csv outputs/figure-4f-interface.pdf
```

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
saved per-run or aggregated results. The R and Python renderers export new
PDFs and do not reproduce the styling of the original PowerPoint panels.

In `trj.txt`, lines 187–229 cover trajectory loading and alignment, lines
230–340 cover coordinate PCA and RMSD, and lines 738–845 cover performance
summaries and heatmaps. Earlier MD setup commands, energy feature extraction,
infectivity model training and prediction, residue importance and mutation
candidate analysis are outside this repository's execution scope. The
remaining panels of Figures 1–6 and Table 1 are also outside its coverage.

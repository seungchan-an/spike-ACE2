# Spike–ACE2 manuscript figures and tables

This repository contains scripts for rendering manuscript panels from
precomputed results and a transcription of the reported Table 2 values.
The scripts invoke no molecular simulations or model fitting.

## Setup

Run the commands from the repository root with Python 3.10 or later.

```sh
python -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

Table 2 requires only the Python standard library.

## Render manuscript outputs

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

The included data support rendering Table 2 directly. Figure 3A, the MCC
heatmaps and the RMSD diagnostic require the precomputed CSVs listed above.
The remaining panels of Figures 1–6 and Table 1 have no renderer in this
repository. The plots use Matplotlib defaults and may differ from the
original PowerPoint panels in appearance.

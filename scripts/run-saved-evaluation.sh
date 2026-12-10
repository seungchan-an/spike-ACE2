#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: bash scripts/run-saved-evaluation.sh OUTPUT-DIR PERF.rds [PERF.rds ...]" >&2
  exit 2
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
output_dir="$1"
shift

Rscript "$script_dir/export-saved-mcc.r" "$output_dir/observations" "$@"
for panel in figure-4f figure-4g figure-5c; do
  for condition in interface with-interchain; do
    name="$panel-$condition"
    Rscript "$script_dir/summarize-mcc.r" "$output_dir/observations/$name.csv" "$output_dir/results/$name.csv"
    python "$script_dir/plot-mcc-heatmap.py" "$output_dir/results/$name.csv" "$output_dir/figures/$name.pdf"
  done
done

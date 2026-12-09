#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: bash scripts/run-trajectory-analysis.sh MANIFEST.csv OUTPUT-DIR" >&2
  exit 2
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
manifest="$1"
output_dir="$2"

Rscript "$script_dir/prepare-trajectories.r" "$manifest" "$output_dir/aligned-trajectories.rds"
Rscript "$script_dir/analyze-trajectories.r" "$output_dir/aligned-trajectories.rds" "$output_dir/results"
Rscript "$script_dir/plot-trajectory-analysis.r" "$output_dir/results" "$output_dir/figures"

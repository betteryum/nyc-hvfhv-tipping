#!/usr/bin/env bash
#SBATCH --job-name=hvfhv-viz-aggregate
#SBATCH --partition=short
#SBATCH --array=1-48%8
#SBATCH --time=00:20:00
#SBATCH --mem=8G
#SBATCH --cpus-per-task=1
#SBATCH --output=logs/viz-agg-%A_%a.out
#SBATCH --error=logs/viz-agg-%A_%a.err

set -euo pipefail

PROJECT_DIR=${SLURM_SUBMIT_DIR:?Submit from the repository root}
DATA=${DATA:?Set DATA to the 48 cleaned monthly Parquet files}
AGG_DIR=${AGG_DIR:-outputs/viz/agg}
VENV=${VENV:-$PROJECT_DIR/.venv}

cd "$PROJECT_DIR"
source "$VENV/bin/activate"
mkdir -p logs "$AGG_DIR"

INPUT=$(find "$DATA" -maxdepth 1 -name 'model_full_*.parquet' -print \
    | sort \
    | sed -n "${SLURM_ARRAY_TASK_ID}p")
test -n "$INPUT"

/usr/bin/time -v -o "logs/viz-agg-time-${SLURM_ARRAY_TASK_ID}.txt" \
    python scripts/viz/aggregate_month.py --input "$INPUT" --out-dir "$AGG_DIR"

#!/usr/bin/env bash
#SBATCH --job-name=hvfhv-full-clean
#SBATCH --partition=short
#SBATCH --array=1-48%2
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=00:30:00
#SBATCH --output=logs/full-clean-%A_%a.out
#SBATCH --error=logs/full-clean-%A_%a.err

set -euo pipefail

PROJECT_DIR=${SLURM_SUBMIT_DIR:?Submit from the repository root}
ROOT=${GROUP_A_FULL_ROOT:?Set GROUP_A_FULL_ROOT to a writable working directory}
VENV=${VENV:-$PROJECT_DIR/.venv}
TASK=$SLURM_ARRAY_TASK_ID

cd "$PROJECT_DIR"
source "$VENV/bin/activate"
export OPENBLAS_NUM_THREADS=1
export OMP_NUM_THREADS=1

test "$TASK" -ge 1 && test "$TASK" -le 48
YEAR=$((2022 + (TASK - 1) / 12))
MONTH=$(printf '%02d' "$(((TASK - 1) % 12 + 1))")
NAME="$YEAR-$MONTH"

mkdir -p logs "$ROOT/clean" "$ROOT/audits" "$ROOT/summaries"
JOB_TMP=$(mktemp -d "${TMPDIR:-/tmp}/hvfhv-full.XXXXXX")
trap 'rm -rf "$JOB_TMP"' EXIT

curl --fail --location --retry 3 --output "$JOB_TMP/raw.parquet" \
    "https://d37ci6vzurychx.cloudfront.net/trip-data/fhvhv_tripdata_$NAME.parquet"
curl --fail --location --retry 3 --output "$JOB_TMP/zones.csv" \
    "https://d37ci6vzurychx.cloudfront.net/misc/taxi_zone_lookup.csv"

/usr/bin/time -v python -u scripts/group_a_full/clean_month.py \
    --input "$JOB_TMP/raw.parquet" \
    --zone-lookup "$JOB_TMP/zones.csv" \
    --year "$YEAR" \
    --month "$MONTH" \
    --sample-fraction 1 \
    --include-dropoff \
    --force \
    --batch-size 100000 \
    --sample-output "$ROOT/clean/model_full_$NAME.parquet" \
    --summary-output "$ROOT/summaries/monthly_summary_$NAME.csv" \
    --audit-output "$ROOT/audits/cleaning_audit_$NAME.json"

du -h "$ROOT/clean/model_full_$NAME.parquet"

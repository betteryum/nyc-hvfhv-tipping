#!/usr/bin/env bash
#SBATCH --job-name=hvfhv-group-b-population
#SBATCH --partition=long
#SBATCH --time=12:00:00
#SBATCH --cpus-per-task=8
#SBATCH --mem=96G
#SBATCH --output=logs/slurm-%x-%j.out
#SBATCH --error=logs/slurm-%x-%j.err

set -euo pipefail

PROJECT_DIR=${SLURM_SUBMIT_DIR:?Submit from the repository root}
INPUT_DIR=${FULL_DIR:?Set FULL_DIR to the 48 cleaned monthly Parquet files}
VENV=${VENV:-$PROJECT_DIR/.venv}
AUDIT_REPORT=reports/audits/full_clean_2022_2025.json
CACHE_DIR=${GROUP_B_CACHE_DIR:-data/interim/group_b_population_cache_v1}
WORK_DIR=${GROUP_B_WORK_DIR:-outputs/group_b_population_work_v1}
OUTPUT_DIR=reports/group_b/full_population
RESOURCE_LOG=logs/time-group-b-population-${SLURM_JOB_ID}.txt

cd "$PROJECT_DIR"
export PYTHONPATH="$PROJECT_DIR${PYTHONPATH:+:$PYTHONPATH}"
source "$VENV/bin/activate"
mkdir -p logs "$CACHE_DIR" "$WORK_DIR" "$OUTPUT_DIR"

export PYTHONHASHSEED=0
export OMP_NUM_THREADS="$SLURM_CPUS_PER_TASK"
export OPENBLAS_NUM_THREADS="$SLURM_CPUS_PER_TASK"
export MKL_NUM_THREADS="$SLURM_CPUS_PER_TASK"
export NUMEXPR_NUM_THREADS="$SLURM_CPUS_PER_TASK"
export MPLCONFIGDIR="$WORK_DIR/matplotlib"

test -d "$INPUT_DIR"
test -f "$AUDIT_REPORT"
python -c 'import json; assert json.load(open("reports/audits/full_clean_2022_2025.json"))["status"] == "PASS"'

/usr/bin/time -v -o "$RESOURCE_LOG" \
    python -m src.group_b.population_pipeline \
    --input-dir "$INPUT_DIR" \
    --audit-report "$AUDIT_REPORT" \
    --population-config configs/group_b/population_run_v1.json \
    --model-decision reports/group_b/b2/model_selection_decision.json \
    --cache-dir "$CACHE_DIR" \
    --work-dir "$WORK_DIR" \
    --output-dir "$OUTPUT_DIR" \
    --b2-config configs/group_b/model_spec_v1.json \
    --bq2-config configs/group_b/bq2_main_effects_v1.json \
    --bq3-config configs/group_b/bq3_interactions_v1.json \
    --bq4-config configs/group_b/bq4_sensitivity_v1.json \
    --batch-size 250000

python scripts/group_b/audit_population_acceptance.py \
    --audit-report "$AUDIT_REPORT" \
    --output-dir "$OUTPUT_DIR"

echo "GROUP B FULL-POPULATION PIPELINE: PASS"

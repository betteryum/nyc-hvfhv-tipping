#!/usr/bin/env bash
#SBATCH --job-name=hvfhv-group-b-diagnostics
#SBATCH --partition=long
#SBATCH --time=04:00:00
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --output=logs/slurm-%x-%j.out
#SBATCH --error=logs/slurm-%x-%j.err

set -euo pipefail

PROJECT_DIR=${SLURM_SUBMIT_DIR:?Submit from the repository root}
FULL_DIR=${FULL_DIR:?Set FULL_DIR to the 48 cleaned monthly Parquet files}
VENV=${VENV:-$PROJECT_DIR/.venv}
WORK_DIR=${GROUP_B_DIAGNOSTIC_WORK_DIR:-data/interim/group_b_population_diagnostics}

cd "$PROJECT_DIR"
export PYTHONPATH="$PROJECT_DIR${PYTHONPATH:+:$PYTHONPATH}"
source "$VENV/bin/activate"
mkdir -p logs "$WORK_DIR"

export MPLBACKEND=Agg
export MPLCONFIGDIR="$WORK_DIR/matplotlib"
export PYTHONHASHSEED=0
export OMP_NUM_THREADS="$SLURM_CPUS_PER_TASK"
export OPENBLAS_NUM_THREADS="$SLURM_CPUS_PER_TASK"
export MKL_NUM_THREADS="$SLURM_CPUS_PER_TASK"
export NUMEXPR_NUM_THREADS="$SLURM_CPUS_PER_TASK"

python scripts/group_b/audit_population_acceptance.py \
    --audit-report reports/audits/full_clean_2022_2025.json \
    --output-dir reports/group_b/full_population

/usr/bin/time -v -o "logs/time-group-b-diagnostics-${SLURM_JOB_ID}.txt" \
    python -m src.group_b.population_diagnostics \
    --input-dir "$FULL_DIR" \
    --work-dir "$WORK_DIR" \
    --batch-size 100000

python scripts/group_b/audit_population_diagnostics.py
echo "GROUP B POPULATION DIAGNOSTICS: PASS"

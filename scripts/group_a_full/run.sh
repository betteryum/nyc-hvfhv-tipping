#!/usr/bin/env bash
set -euo pipefail

export OPENBLAS_NUM_THREADS=${SLURM_CPUS_PER_TASK:-1}
export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK:-1}

PYTHON_BIN=${PYTHON_BIN:-python}
ROOT=${GROUP_A_FULL_ROOT:?Set GROUP_A_FULL_ROOT to the Group A working directory}

case "${1:-}" in
    prepare_data|fit_models|predict|check_predictions) SCRIPT=$1 ;;
    *)
        echo "Use: run.sh prepare_data|fit_models|predict|check_predictions" >&2
        exit 2
        ;;
esac
shift

/usr/bin/time -v "$PYTHON_BIN" -u "scripts/group_a_full/$SCRIPT.py" --root "$ROOT" "$@"

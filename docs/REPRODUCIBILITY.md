# Reproducibility

## Inputs

Full reproduction requires:

- the 48 monthly NYC TLC HVFHV Parquet files for 2022-2025;
- the official TLC taxi-zone lookup and shapefile;
- Python 3.11 with the three requirements files; and
- a Slurm cluster for the population-scale jobs.

Raw and row-level derived data are intentionally excluded from Git.

## Environment variables

The public Slurm scripts contain no user-specific absolute paths. Set inputs at
submission time:

```bash
export FULL_DIR=/path/to/clean/monthly/parquet
export GROUP_A_FULL_ROOT=/path/to/group-a-workspace
export DATA="$FULL_DIR"
export VENV="$PWD/.venv"
```

## Main jobs

```bash
mkdir -p logs reports/audits
sbatch --export=ALL,FULL_DIR="$FULL_DIR",VENV="$VENV" slurm/audit_full_clean.sbatch

sbatch --export=ALL,FULL_DIR="$FULL_DIR",VENV="$VENV" \
  slurm/group_b_population_pipeline.sbatch

sbatch --export=ALL,FULL_DIR="$FULL_DIR",VENV="$VENV" \
  slurm/group_b_population_diagnostics.sbatch

sbatch --export=ALL,DATA="$FULL_DIR",VENV="$VENV" \
  slurm/viz_aggregate_array.sbatch
```

The recorded-tip workflow is invoked through `scripts/group_a_full/run.sh` after
setting `GROUP_A_FULL_ROOT`. Its cleaning array is
`scripts/group_a_full/clean_month.sbatch`.

## Local verification

```bash
python -m ruff check src scripts tests validation
python -m ruff format --check src scripts tests validation
python -m pytest -q tests/group_b
python scripts/verify_public_release.py
```

`reports/checksums.sha256` covers every curated report artifact except the checksum
file itself.

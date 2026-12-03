# Project provenance

This repository is Youming Li's portfolio release of a collaborative university
project analyzing NYC TLC high-volume for-hire vehicle tipping.

## Source and authorization

The release consolidates the completed analytical code and evidence with the
project team's agreement that members may maintain personal portfolio editions.
It covers shared cleaning, recorded-tip modeling, positive-tip amount modeling,
diagnostics, sensitivity analysis, and visualization.

Source project: <https://github.com/danica-yang-star/DSCP-NYC-Taxi-Project>

## Release construction

This public candidate was created as a new single-commit snapshot from the
privately verified integration checkpoint. It intentionally excludes development
branches, internal handoff material, campus-specific paths, Slurm logs, raw data,
row-level predictions, and superseded sample outputs.

## Evidence boundary

- Committed tables, figures, model artifacts, and summaries are derived evidence
  from completed full-data runs.
- Raw TLC trip records and row-level derived data are not stored in Git.
- Recorded tips do not include unobserved cash tips.
- Statistical results are observational associations, not causal effects.
- Pilot code paths may exist for local validation, but reported portfolio results
  come from the full-population artifacts under `reports/`.

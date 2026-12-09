# NYC Ride-Hailing Tipping at Population Scale

[![Quality checks](https://github.com/betteryum/nyc-hvfhv-tipping/actions/workflows/quality.yml/badge.svg)](https://github.com/betteryum/nyc-hvfhv-tipping/actions/workflows/quality.yml)

An end-to-end Python and Slurm project for studying recorded tipping behavior in
New York City high-volume for-hire vehicle trips. The analysis covers 48 monthly
partitions from 2022 through 2025 and separates two questions:

1. **Whether a trip has a recorded tip** (binary logistic regression).
2. **How large the tip is among positive-tip trips** (log-normal regression with
   Duan smearing, compared with Gamma regression).

The full cleaned data contain **927,632,367 trips**. After the frozen eligibility
rules, **927,013,004 trips** enter the tipping-probability workflow and
**180,532,712 positive-tip trips** enter the tip-amount workflow. Recorded
positive tips therefore account for **19.47%** of eligible trips.

> This is an observational analysis of recorded tips. Cash tips are not captured,
> and the reported adjusted differences do not establish causation.

## What this project demonstrates

- Audited 48 Parquet partitions for schema, time range, missingness, and row counts.
- Built bounded-memory model pipelines instead of loading the population into RAM.
- Ran reproducible Slurm jobs with resource tracking and acceptance checks.
- Evaluated positive-tip amount models on a future-year holdout before full refitting.
- Produced borough, airport, route, fare, weekday, and hourly visualizations from
  full-population aggregates.
- Added tests, acceptance checks, sensitivity analysis, and diagnostics.

## Pipeline

| Stage | Population | Method | Main output |
|---|---:|---|---|
| Cleaning and audit | 927.6M trips | 48 monthly PyArrow/Parquet partitions | Validated model-ready data |
| Recorded-tip model | 927.0M eligible trips | Logistic regression | Tip probability estimates |
| Positive-tip amount model | 180.5M tipped trips | Log-normal OLS + Duan smearing | Adjusted mean contrasts |
| Amount-model validation | 46.1M tipped trips from 2025 | Future-year holdout | RMSE, MAE, calibration |
| Visualization | 927.0M eligible trips | Monthly Slurm aggregation | Maps and temporal summaries |

The recorded-tip model used 741,610,404 training rows and 185,402,600 held-out
rows. For the amount model, log-normal and Gamma candidates were fit on 134,416,843
positive-tip trips from 2022-2024 and compared on 46,115,869 positive-tip trips
from 2025. Both candidates adjusted for base fare, trip distance, platform,
calendar year, calendar month, pickup borough, pickup hour, and pickup weekday.
After the log-normal model achieved the lower future-year error, its primary
main-effects specification was refit on all 180,532,712 positive-tip trips from
2022-2025. Duan smearing converted log-scale predictions to mean dollars.

## Selected results

The 2025 amount-model comparison favored log-normal regression with Duan smearing
over Gamma regression (RMSE **$3.193 vs. $3.320**; MAE **$1.975 vs. $2.013**).
After adjustment for fare, distance, platform, year, month, pickup borough, pickup
hour, and pickup weekday:

- a 10% higher fare was associated with an **8.25% higher** modeled mean positive tip;
- Lyft trips had a **13.37% higher** modeled mean positive tip than Uber trips;
- one additional mile was associated with a **0.25% higher** modeled mean positive tip;
- Bronx, Brooklyn, Queens, and Staten Island pickup trips had lower adjusted mean
  positive tips than Manhattan pickup trips.

Sensitivity and leave-one-year-out analyses preserved the main directions.
Diagnostics showed tail departures. In the highest 2025 prediction decile,
observed tips averaged **$18.50** while predictions averaged **$16.70**, a **9.7%**
underprediction. The model therefore supports adjusted population summaries rather
than causal or individual-trip claims.

## Full-population figures

| Recorded tipping across pickup zones | Adjusted positive-tip effects |
|---|---|
| ![NYC pickup-zone tipping maps](reports/viz/figures/map_tip_rate_vs_ratio.png) | ![Adjusted positive-tip effects](reports/group_b/figures/bq2/bq2_primary_effects_population.png) |

More figures are available in [`reports/viz/figures`](reports/viz/figures) and
[`reports/group_b/figures`](reports/group_b/figures).

## Repository guide

| Path | Purpose |
|---|---|
| [`src/common`](src/common) | Shared monthly cleaning logic |
| [`scripts/group_a_full`](scripts/group_a_full) | Full-population recorded-tip preparation and fitting |
| [`src/group_b`](src/group_b) | Positive-tip candidates, effects, interactions, and diagnostics |
| [`scripts/viz`](scripts/viz) | Full-data aggregation and plotting |
| [`slurm`](slurm) | Parameterized Slurm job specifications |
| [`tests/group_b`](tests/group_b) | Unit and pipeline tests |
| [`reports`](reports) | Curated full-population results and figures |
| [`docs`](docs) | Methodology, reproduction, limitations, and results |

## Quick verification

Create a Python 3.11 environment and install the workflow dependencies:

```bash
python3.11 -m venv .venv
source .venv/bin/activate
pip install -r requirements-group-a.txt
pip install -r requirements-group-b.txt
pip install -r requirements-viz.txt
```

Run the committed-code and evidence checks:

```bash
python -m ruff check src scripts tests validation
python -m ruff format --check src scripts tests validation
python -m pytest -q tests/group_b
python scripts/verify_public_release.py
```

Raw and row-level derived data are excluded from Git. Full reproduction requires
the 48 NYC TLC HVFHV monthly Parquet files, the TLC taxi-zone lookup/shapefile, and
a Slurm environment. See [`docs/REPRODUCIBILITY.md`](docs/REPRODUCIBILITY.md).

## Computing profile

The final positive-tip population job used 8 CPUs, completed in **2:53:55**, and
reached **4.15 GiB** peak memory. A separate Slurm array summarized zones and fares
through 48 monthly tasks, with up to 8 running concurrently; each task took about
30 seconds and used about 4 GiB. The pipeline separates monthly scans, aggregated
outputs, and bounded-memory model fitting so runs remain auditable and restartable.

## Data and provenance

Trip records come from the
[NYC Taxi & Limousine Commission Trip Record Data](https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page).
No raw trip records or row-level predictions are committed. See
[`PROVENANCE.md`](PROVENANCE.md) for the collaboration and release history.

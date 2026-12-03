# Results summary

## Data scale

- Cleaned trips: 927,632,367
- Shared model-eligible trips: 927,013,004
- Positive-tip amount population: 180,532,712
- Months: 48, covering 2022-2025

## Positive-tip model validation

On the 2025 holdout, log-normal OLS with Duan smearing achieved RMSE $3.193 and
MAE $1.975. Gamma regression with a log link achieved RMSE $3.320 and MAE $2.013.

## Adjusted positive-tip associations

- Fare 10% higher: 8.250% higher modeled mean positive tip
  (95% month-clustered CI 8.121%-8.379%).
- Lyft versus Uber: 13.374% higher
  (95% CI 12.668%-14.083%).
- One additional mile: 0.246% higher
  (95% CI 0.151%-0.341%).
- One later calendar year: 0.645% lower
  (95% CI 0.407%-0.883% lower).

Relative to Manhattan pickup trips, adjusted means were 10.33% lower in the Bronx,
8.59% lower in Brooklyn, 4.25% lower in Queens, and 2.98% lower in Staten Island.

## Stability and diagnostics

Core directions were preserved under tail exclusions and leave-one-year-out fits.
Prespecified interactions added little incremental fit. Residual and calibration
checks show that the working model is useful for adjusted summaries but not exact
distributional or individual-level prediction claims.

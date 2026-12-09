# Results summary

## Data scale

- Cleaned trips: 927,632,367
- Shared model-eligible trips: 927,013,004
- Positive-tip amount population: 180,532,712
- Months: 48, covering 2022-2025

## Positive-tip model validation

Log-normal OLS with Duan smearing and Gamma regression with a log link were fit
on 134,416,843 positive-tip trips from 2022-2024 and compared on 46,115,869
positive-tip trips from 2025. Both adjusted for base fare, trip distance, platform,
calendar year, calendar month, pickup borough, pickup hour, and pickup weekday.

On the 2025 holdout, the log-normal model achieved RMSE $3.193 and MAE $1.975;
the Gamma model achieved RMSE $3.320 and MAE $2.013. The lower-error log-normal
specification was then refit on all 180,532,712 positive-tip trips from 2022-2025,
with Duan smearing used to express modeled means in dollars.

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
Prespecified interactions added little incremental fit. In the highest 2025
prediction decile, the observed mean was $18.50 and the predicted mean was $16.70,
a 9.7% underprediction. Together with residual tail departures, this shows that the
working model is useful for adjusted summaries but not exact distributional or
individual-level prediction claims.

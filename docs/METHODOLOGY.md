# Methodology

## Scope

The project analyzes NYC TLC high-volume for-hire vehicle trips from January 2022
through December 2025. Monthly Parquet files are processed independently and then
combined through audited manifests and aggregated outputs.

## Eligibility and outcomes

The shared cleaning layer validates timestamps, platform labels, fares, distances,
pickup locations, and required fields. The two-part analysis then separates:

1. the probability that a valid trip has a recorded positive tip; and
2. the tip amount conditional on a recorded positive tip.

This distinction prevents zero tips from being treated as ordinary positive-tip
amounts and keeps probability and amount interpretations separate.

## Recorded-tip model

The first component uses logistic regression with fare, distance, platform, pickup
borough, hour, weekday, year, and month predictors. The full-data workflow saves a
fixed stratified train/test manifest, fitted coefficients, covariance estimates,
and prediction-integrity checks.

## Positive-tip amount model

Log-normal and Gamma candidates were fit on 2022-2024 positive-tip trips and
compared on a future-year validation set containing 2025 positive-tip trips. Both
used the same core adjustment set: log base fare, log1p trip distance, platform,
calendar year, calendar month, pickup borough, pickup hour, and pickup weekday.
The frozen candidate formulas also included prespecified platform-by-year and
platform-by-borough interactions.

The log-normal candidate regresses log tip amount on those predictors, and Duan
smearing converts log-scale predictions to mean dollars. The Gamma candidate uses
a log link. Selection was based on 2025 prediction error; because the log-normal
candidate had the lower RMSE, its 49-parameter primary main-effects specification
was refit on all 2022-2025 positive-tip trips for the reported associations.

Standard errors are clustered by 48 year-month groups. Tail exclusions, alternative
outcomes, interaction analyses, and leave-one-year-out fits assess stability.

## Diagnostics

Diagnostics cover residual location and spread, Q-Q behavior, leverage and Cook's
distance screening, future-year calibration, and prediction error. Influence
screening did not trigger automatic row deletion. Diagnostic shortcomings are
reported as limitations rather than repaired through post hoc model selection.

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

Candidate comparison used 2022-2024 for development and 2025 as a future-year
validation period. The selected working model regresses log tip amount on log fare,
log1p distance, pickup time, borough, platform, year, and month. Duan smearing
converts log-scale predictions to dollar means. A Gamma model with log link provides
a prespecified response-family comparison.

The final association model is refit on all 2022-2025 positive-tip trips. Standard
errors are clustered by 48 year-month groups. Prespecified platform interactions,
tail exclusions, alternative outcomes, and leave-one-year-out fits assess stability.

## Diagnostics

Diagnostics cover residual location and spread, Q-Q behavior, leverage and Cook's
distance screening, future-year calibration, and prediction error. Influence
screening did not trigger automatic row deletion. Diagnostic shortcomings are
reported as limitations rather than repaired through post hoc model selection.

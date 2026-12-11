# TransAW 0.4.1

- Clarify source weights, post-lasso refitting, cross-fitting, and regularization terminology.
- Distinguish regression tuning from the penalty on the weights of sources.
- Preserve the estimator, function arguments, and saved-result formats.

# TransAW 0.4.0

- Use the one-standard-error rule for source and target lasso penalties.
- Reselect the source lasso regularization parameter whenever the source weights change, keeping CV folds fixed.
- Report the final source penalties and selected predictors for both target folds.

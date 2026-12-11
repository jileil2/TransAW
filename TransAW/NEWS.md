# TransAW 0.4.3

- Align the descriptions of bilevel estimation, Neyman orthogonality, the target learning folds, and the sparse target adjustment with the manuscript.
- Use the manuscript's names for the source lasso penalty, target adjustment penalty, and penalty multiplier.
- Clarify the effective source sample size and prediction-evaluation terminology without changing the estimator.

# TransAW 0.4.2

- Align documentation with the manuscript: weights of sources and post-lasso least squares.
- Preserve estimation procedures and numerical results.

# TransAW 0.4.1

- Clarify weights of sources, post-lasso least squares, cross-fitting, and regularization terminology.
- Distinguish regression tuning from the penalty on the weights of sources.
- Preserve the estimator, function arguments, and saved-result formats.

# TransAW 0.4.0

- Use the one-standard-error rule for source and target lasso penalties.
- Reselect the source lasso regularization parameter whenever the weights of sources change, keeping CV folds fixed.
- Report the final source penalties and selected predictors for both target folds.

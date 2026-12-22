# TransAW

The TransAW package estimates regression coefficients for a target population using observations from related populations. The predictors are common to all populations, but their associations with the response may differ.

Trans-AW chooses how much to borrow from each source by minimizing penalized prediction loss on one half of the target sample. For each choice of weights, a weighted LASSO selects predictors in the source data, and least squares estimates their coefficients. The weights are nonnegative and sum to one.

On the other half of the target sample, an orthogonal correction removes the first-order effect of estimating the weights. A LASSO regression of the target residuals then estimates a sparse adjustment to the coefficients. The two halves exchange roles, and Trans-AW averages the resulting coefficient estimates.

## Installation

```r
install.packages("remotes")
remotes::install_github("jileil2/TransAW", subdir = "TransAW")
library(TransAW)
```

The package uses `glmnet` and `nloptr` (`nloptr >= 2.2.0`).

## Example

In this example, the first source shares the target regression coefficients. In the second source, the first two coefficients have the opposite signs and a third predictor is associated with the response.

```r
library(TransAW)

set.seed(42)
simulate_sample <- function(n, beta) {
  x <- matrix(rnorm(n * length(beta)), nrow = n)
  colnames(x) <- paste0("x", seq_along(beta))
  data.frame(y = drop(x %*% beta) + rnorm(n), x)
}

target <- simulate_sample(90, c(1, -1, 0, 0))
sources <- list(
  similar   = simulate_sample(100, c(1, -1, 0, 0)),
  different = simulate_sample(70, c(-1, 1, 1, 0))
)

fit <- TransAW(y ~ . - 1, data = target, sources = sources, seed = 42)

summary(fit)                            # Weights of sources and diagnostics
coef(fit)                               # Estimated target regression coefficients
fit$fold_weights                        # Weights estimated on each target fold
predict(fit, newdata = target[1:3, -1]) # Target predictions
plot(fit)                               # Mean weights of sources
```

Compare the weights of the two sources in `fit$weights`. The rows of `fit$fold_weights` show how these estimates vary across the two target folds.

## Input data

`TransAW()` accepts either data frames specified by a formula or lists containing predictor matrices and response vectors.

For **data frames**, the target and every source must contain a numeric response and the same numeric predictors. The regression has no intercept, so use `- 1` in the formula (for example, `y ~ . - 1`).

For **matrix inputs**, omit the formula.

```r
fit <- TransAW(
  data = list(x = target_x, y = target_y),
  sources = list(
    source1 = list(x = source1_x, y = source1_y),
    source2 = list(x = source2_x, y = source2_y)
  )
)
```

The package matches named predictors by column name. For unnamed matrices, use the same column order throughout. Put predictors on comparable scales before estimation, as the package does not standardize them. All values must be numeric and finite. The minimum sample sizes are 12 observations in the target and six across all sources, with at least two predictors.

## Choosing the penalties

Trans-AW uses the [one-standard-error rule](https://glmnet.stanford.edu/articles/glmnet.html) for both LASSO penalties. It selects the largest penalty whose mean cross-validation error is within one standard error of the minimum. Trans-AW reselects the penalty for the source regression as the weights change, keeping the cross-validation folds fixed. The argument `nfolds` controls this cross-validation. Cross-fitting always uses two target folds.

The penalty on the weights of sources favors a larger effective source sample size. Its coefficient is the product of `multiplier` (default 0.01) and the sample variance of the target response in the fold used to estimate the weights.

## Results

| Command or component | Result |
| --- | --- |
| `coef(fit)` | Final target regression coefficients |
| `predict(fit, newdata)` | Predicted responses for new observations |
| `fit$weights` | Mean estimated weight for each source |
| `fit$fold_weights` | Weights of sources estimated on the two target learning folds |
| `summary(fit)` | Estimated weights of sources and numerical diagnostics |
| `fit$diagnostics` | Optimization status, effective source sample size, and orthogonalization diagnostics |
| `plot(fit)` | Bar plot of mean weights of sources |

For each target fold, `fit$source_lambda` gives the selected penalty and `fit$source_support` identifies the predictors selected by the weighted LASSO. When all sources share the same predictor matrix in the same row order, `shared_design = TRUE` speeds up the least squares calculation.

See `?TransAW` for the full list of arguments and the [example script](inst/examples/getting-started.R) for a complete analysis.

## Reference

Lin, J., Liu, M., Wang, W., and Wang, H. J. *Adaptive Weighting of Sources in Transfer Learning for High-Dimensional Linear Regression*. Manuscript.

## License

GPL-3.

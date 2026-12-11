# TransAW

**TransAW** is an R package for **adaptive weighting of sources in high-dimensional linear regression**. It estimates a target regression coefficient vector using data from multiple source populations, which may differ from the target and from one another.

Trans-AW estimates **continuous weights of sources using the empirical prediction loss in the target sample**. The weights balance agreement with the target against the precision gained from combining source data. Since the target sample is also used to estimate these weights, Trans-AW uses orthogonalization and cross-fitting to limit the effect of weight-estimation error. A final sparse adjustment accounts for differences between the weighted source regression and the target regression.

## How Trans-AW works

The estimator has four steps:

1. **Bilevel weight estimation.** Weights of sources are chosen to minimize the empirical squared-error loss on one target fold, with a penalty favoring a larger effective source sample size. For each candidate weight vector, a weighted lasso selects predictors, followed by post-lasso least squares on those predictors.
2. **Orthogonalization.** An orthogonal correction adjusts the source coefficient estimate for error in estimating the weights of sources. Two-fold cross-fitting separates the target observations used to estimate the weights from those used to evaluate the score and Hessian.
3. **Sparse target adjustment.** A lasso regression on the complementary target fold estimates the remaining source–target coefficient difference, allowing the target data to focus on this difference rather than estimating the full coefficient vector from scratch.
4. **Final estimator.** The two target folds exchange roles, and the resulting coefficient estimates are averaged.

The weights of sources are **nonnegative and sum to one**. They weight the average squared-error loss within each source dataset.

The package accompanies *Adaptive Weighting of Sources in Transfer Learning for High-Dimensional Linear Regression*.

## Installation

Install the package from GitHub:

```r
install.packages("remotes")
remotes::install_github("jileil2/TransAW", subdir = "TransAW")
library(TransAW)
```

The package uses `glmnet` and `nloptr` (`nloptr >= 2.2.0`).

## Example

The target and source datasets must use the same predictors, but may have different sample sizes and regression coefficients. Here, one source resembles the target and the other has different regression coefficients.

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

The estimated weights of sources describe how Trans-AW combines the two source datasets; the fitted regression coefficients are intended for prediction in the target population.

## Input data

`TransAW()` accepts either data frames specified by a formula or lists containing predictor matrices and response vectors.

For **data frames**, the target and every source must contain a numeric response and the same numeric predictors. The regression has no intercept, so use `- 1` in the formula (for example, `y ~ . - 1`).

For **matrix inputs**, omit the formula:

```r
fit <- TransAW(
  data = list(x = target_x, y = target_y),
  sources = list(
    source1 = list(x = source1_x, y = source1_y),
    source2 = list(x = source2_x, y = source2_y)
  )
)
```

Named predictors are matched across datasets by column name; unnamed matrices must use the same column order. Predictors should have consistent definitions and scales across populations. **The package does not automatically standardize predictors.** It requires at least 12 target observations, two predictors, and six observations across the sources; all predictors and responses must be finite numeric values.

## Penalty selection

Both the source lasso and sparse target adjustment select their regularization parameters by cross-validation (CV) using the one-standard-error rule (`lambda.1se`). This selects the largest regularization parameter whose mean CV error is within one estimated standard error of the minimum, with the standard error evaluated at the minimum-error choice. At each candidate vector of weights, weighted CV reselects the source lasso regularization parameter. The CV folds stay fixed throughout the weight optimization. See the [glmnet documentation](https://glmnet.stanford.edu/articles/glmnet.html) for the one-standard-error rule.

Cross-fitting uses two target folds to separate estimation of the weights of sources from the orthogonal correction and sparse target adjustment. The `nfolds` argument controls regression CV, not the number of cross-fitting folds.

The `multiplier` argument controls a separate penalty on the weights of sources. This penalty penalizes deviations from weights proportional to source sample sizes; its default multiplier is `0.01`.

The fitted object stores the final source lasso regularization parameter and selected predictor indices for each target fold in `source_lambda` and `source_support`.

## Fitted results

| Command or component | Result |
| --- | --- |
| `coef(fit)` | Final target regression coefficients |
| `predict(fit, newdata)` | Predicted responses for new observations |
| `fit$weights` | Mean estimated weight for each source |
| `fit$fold_weights` | Weights of sources from the two target folds used for weight estimation |
| `summary(fit)` | Estimated weights of sources and numerical diagnostics |
| `fit$diagnostics` | Optimization status, effective source sample size, and orthogonalization diagnostics |
| `plot(fit)` | Bar plot of mean weights of sources |

The main options are `multiplier` (multiplier for the penalty on the weights of sources; default `0.01`), `seed`, and `nfolds` (lasso cross-validation folds). For sources sharing an identical design matrix in the same row order, `shared_design = TRUE` enables a specialized calculation. The `coordinates` and `fold_weights` arguments are intended for alternative orthogonalization calculations and reproducibility checks.

For complete argument definitions and further examples, run:

```r
?TransAW
```

A standalone example is available in [`inst/examples/getting-started.R`](inst/examples/getting-started.R).

## Reference

Lin, J., Wang, H. J., Liu, M., and Wang, W. *Adaptive Weighting of Sources in Transfer Learning for High-Dimensional Linear Regression*. Manuscript.

## License

GPL-3.

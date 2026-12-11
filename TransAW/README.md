# TransAW

**TransAW** is an R package for **adaptive weighting of sources in high-dimensional linear regression**. It estimates a target regression coefficient vector using data from multiple source populations, which may differ from the target and from one another.

Trans-AW estimates **continuous weights of sources by minimizing target prediction loss**. This accommodates source–target heterogeneity while borrowing information to estimate the target regression coefficient. An orthogonal correction based on Neyman orthogonality addresses estimation error in the weights, and a sparse target adjustment accounts for the remaining source–target coefficient difference.

## How Trans-AW works

The estimator has three steps:

1. **Bilevel estimation.** At the lower level, weighted lasso selects variables from the source datasets and post-lasso least squares estimates the regression coefficient on those variables. At the upper level, the weights are chosen to minimize penalized target prediction loss on a target learning fold.
2. **Orthogonalization.** Using the weights estimated on one target fold, the method constructs an orthogonalized post-lasso coefficient with the target score and Hessian evaluated on the other fold. The score and Hessian are calculated from the penalized target prediction loss.
3. **Sparse target adjustment.** A lasso regression of the target residuals on the predictors estimates the remaining source–target coefficient difference. This adjustment is added to the orthogonalized post-lasso coefficient.

The method uses two-fold cross-fitting: the target folds exchange roles, and the two coefficient estimators are averaged after the sparse target adjustment.

The weights of sources are **nonnegative and sum to one**, so they lie on the simplex. They weight the average squared-error loss within each source dataset.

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

## Optimization and tuning parameter selection

The source lasso penalty and target adjustment penalty are selected by cross-validation (CV) using the one-standard-error rule (`lambda.1se`). This selects the largest regularization parameter whose mean CV error is within one estimated standard error of the minimum, with the standard error evaluated at the minimum-error choice. At each candidate vector of weights, weighted CV reselects the source lasso penalty. The CV folds stay fixed throughout the bilevel optimization. See the [glmnet documentation](https://glmnet.stanford.edu/articles/glmnet.html) for the one-standard-error rule.

Cross-fitting uses two target folds to separate estimation of the weights of sources from the orthogonal correction and sparse target adjustment. The `nfolds` argument controls regression CV, not the number of cross-fitting folds.

The `multiplier` argument is the penalty multiplier `c_gamma` for the penalty on the weights of sources. Within each target learning fold, the multiplier is scaled by the empirical variance of the target response to obtain the penalty coefficient `lambda_gamma`. The default multiplier is `0.01`.

This penalty favors a larger effective source sample size, defined as `1 / sum(gamma^2 / n_source)`, where `gamma` contains the weights of sources and `n_source` their sample sizes.

The fitted object stores the final source lasso penalty and indices of the variables selected by weighted lasso for each target fold in `source_lambda` and `source_support`.

## Fitted results

| Command or component | Result |
| --- | --- |
| `coef(fit)` | Final target regression coefficients |
| `predict(fit, newdata)` | Predicted responses for new observations |
| `fit$weights` | Mean estimated weight for each source |
| `fit$fold_weights` | Weights of sources estimated on the two target learning folds |
| `summary(fit)` | Estimated weights of sources and numerical diagnostics |
| `fit$diagnostics` | Optimization status, effective source sample size, and orthogonalization diagnostics |
| `plot(fit)` | Bar plot of mean weights of sources |

The main options are `multiplier` (multiplier for the penalty on the weights of sources; default `0.01`), `seed`, and `nfolds` (lasso cross-validation folds). For sources sharing an identical design matrix in the same row order, `shared_design = TRUE` enables a more efficient calculation of post-lasso least squares. The `coordinates` and `fold_weights` arguments are intended for alternative orthogonalization calculations and reproducibility checks.

For complete argument definitions and further examples, run:

```r
?TransAW
```

A standalone example is available in [`inst/examples/getting-started.R`](inst/examples/getting-started.R).

## Reference

Lin, J., Wang, H. J., Liu, M., and Wang, W. *Adaptive Weighting of Sources in Transfer Learning for High-Dimensional Linear Regression*. Manuscript.

## License

GPL-3.

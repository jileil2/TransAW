\name{TransAW}
\alias{TransAW}
\alias{print.TransAW}
\alias{summary.TransAW}
\alias{print.summary.TransAW}
\alias{coef.TransAW}
\alias{predict.TransAW}
\alias{plot.TransAW}
\title{Adaptive Weighting of Sources for Target Linear Regression}
\description{Estimate target regression coefficients from one target sample and
one or more source samples using two-fold cross-fitting.}
\usage{
TransAW(formula = NULL, data, sources, multiplier = 0.01,
        seed = 1L, nfolds = 5L, shared_design = FALSE,
        fold_weights = NULL, coordinates = c("weights", "log_weights"))

\method{predict}{TransAW}(object, newdata, ...)
\method{coef}{TransAW}(object, ...)
\method{summary}{TransAW}(object, ...)
\method{plot}{TransAW}(x, y, ...)
}
\arguments{
\item{formula}{An additive formula specifying a numeric response and numeric
predictor columns, such as \code{y ~ . - 1} or \code{y ~ x1 + x2 - 1}.
Specify a zero intercept. Omit the formula for matrix inputs.}
\item{data}{Target data frame for the formula, or a list with a numeric
matrix \code{x} and a numeric response vector \code{y}. Supply at least
12 target observations and two predictors. All values used must be finite.}
\item{sources}{A list of source datasets, each in the target format.
Source names label fitted weights. Supply at least one observation per source and
at least six source observations in total. Use the same predictors and units in each dataset.
Named predictors are aligned by name. Unnamed matrices are aligned by position.}
\item{multiplier}{Nonnegative multiplier for the penalty on the weights of sources.
This is \eqn{c_\gamma} in the manuscript. Multiplying it by the empirical
variance of the target response on the target learning fold gives the
penalty coefficient \eqn{\lambda_\gamma}. It is separate from the source lasso
penalty and target adjustment penalty selected by cross-validation. The default is 0.01. Zero removes the penalty on weights of sources.}
\item{seed}{Nonnegative integer controlling the two-fold target split for cross-fitting and the regression CV folds.
The fit preserves the caller's random-number state.}
\item{coordinates}{Coordinates for the orthogonal correction. The kinase
analysis uses analytic derivatives in the weights of sources (the default).
The simulation uses finite differences in centered log-weight coordinates.
Numerical Hessian stabilization is applied in the chosen coordinates.}
\item{fold_weights}{Optional matrix for recomputing the estimator at previously estimated weights.
Use the original data, row order and seed. Rows must be named A_to_B and B_to_A
and columns must match the source names. Each row sums to one. The method
recomputes the source regression, orthogonal correction and target adjustment
at those weights. The default estimates new weights.}
\item{shared_design}{Use the common-design calculation for source datasets with
identical predictor matrices in the same row order. Source cross-validation
still uses all stacked observations. The kinase analysis uses this option.}
\item{nfolds}{Requested number of lasso cross-validation folds (at least three),
separate from the two target folds used for cross-fitting.
The implementation caps this at the larger of three and one tenth of the
current sample size, rounded down.}
\item{object, x}{A fitted TransAW model.}
\item{newdata}{A numeric design matrix or data frame for new observations.
For a formula fit, data frames may contain additional columns.}
\item{y}{Unused in a plot of the weights of sources.}
\item{...}{Additional arguments. The plot passes these to \code{barplot}.}
}
\details{
The estimator uses squared-error loss for linear regression without an
intercept or automatic predictor standardization. For each candidate vector of weights, weighted cross-validation selects the source lasso
penalty using the one-standard-error rule (\code{lambda.1se}).
The source CV folds remain fixed throughout the bilevel optimization. The resulting
lasso selects the predictors used in the post-lasso least-squares estimator,
with a small ridge term for numerical stability. Starting at
weights proportional to source sizes, COBYLA searches the simplex using one
target fold's mean squared prediction error plus a weighted squared deviation
from the sample-size-proportional weights. The penalty coefficient is the multiplier times
the target learning fold's response variance (mean squared deviation from its mean,
floored at \code{1e-10}). Each observation in source k receives its source's
weight divided by its sample size, with a small numerical weight floor in the
lasso solver.

The orthogonal correction is based on Neyman orthogonality. The target
score and Hessian of the penalized target prediction loss are evaluated on
the complementary target fold to construct the orthogonalized post-lasso
coefficient. A sparse target adjustment estimates the remaining
source--target coefficient difference by lasso regression of the target
residuals on the predictors. The target adjustment penalty is also selected
using \code{lambda.1se}. The one-standard-error rule selects the largest
regularization parameter whose mean CV error is no more than one estimated
standard error above the minimum; the standard error is evaluated at the
minimum-error choice. The method swaps the
two folds and averages the final coefficient vectors. A single source has unit
weight. All design columns should be on scientifically appropriate common
scales. Regression cross-validation requires usable predictor and response variation
in its training subsets.

For weights \eqn{\gamma_k} and source sample sizes \eqn{n_k}, the effective
source sample size is \eqn{\{\sum_k \gamma_k^2/n_k\}^{-1}}. The penalty on
the weights of sources favors a larger effective source sample size.
}
\value{
\code{TransAW()} returns an object of class \code{TransAW} with components
\item{coefficients}{Target regression coefficient vector averaged over the two cross-fitting directions.}
\item{weights, fold_weights}{Weights of sources averaged over the two target folds and a matrix with each
direction's weights. Row A_to_B learns weights on fold A and adjusts on B.}
\item{diagnostics}{One row per direction with fold sizes, penalized objective,
optimizer status, effective source sample size, score norm and Hessian diagnostics.}
\item{folds}{Target row indices for each half.}
\item{source_lambda}{Named vector of source lasso penalties selected at the
final weights in directions A_to_B and B_to_A.}
\item{source_support}{Indices of the variables selected by weighted lasso in each direction
(the selected support).}
\item{initial_source_lambda}{Source lasso penalty selected at
initial weights proportional to source sample sizes.}
\item{source_tuning}{Source lasso penalty selection rule.}
\item{multiplier}{Multiplier for the penalty on the weights of sources.}
\item{source_sizes, predictors, formula, call}{Source sample sizes, target
predictor names (or NULL), supplied formula and matched call.}
\code{coef} returns the coefficient vector. \code{predict} returns one numeric
prediction per row. \code{summary} returns the model dimensions, table of the weights of sources, penalty multiplier and fold diagnostics. \code{plot} displays the mean
weights of sources and invisibly returns bar positions.
}
\examples{
set.seed(3)
sample_data <- function(n, b) {
  x <- matrix(rnorm(3 * n), ncol = 3)
  list(x = x, y = drop(x \%*\% b) + rnorm(n))
}
target <- sample_data(60, c(1, -1, 0))
sources <- list(first = sample_data(80, c(1, -1, 0)),
                second = sample_data(65, c(-1, 1, 0)))
fit <- TransAW(data = target, sources = sources)
summary(fit)
predict(fit, target$x[1:3, , drop = FALSE])
}

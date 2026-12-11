# With identical design matrices across sources, a weighted sum of squared errors
# differs from regression on the weighted mean response by a constant.
shared_source_fit <- function(cohorts) {
  x <- cohorts[[1]]$x
  if (!all(vapply(cohorts, function(s) identical(s$x, x), logical(1)))) {
    stop("A shared design requires identical source predictor matrices and row order.")
  }
  responses <- do.call(cbind, lapply(cohorts, "[[", "y"))
  gram <- crossprod(x) / nrow(x)
  xy <- crossprod(x, responses) / nrow(x)
  cache <- new.env(parent = emptyenv())

  function(gamma, support) {
    # The weighted CV fit on stacked observations supplies the support.
    beta <- numeric(ncol(x))
    if (length(support)) {
      key <- paste(support, collapse = ",")
      if (is.null(cache[[key]])) {
        normal <- gram[support, support, drop = FALSE]
        diag(normal) <- diag(normal) + 1e-8
        factor <- chol(normal)
        cache[[key]] <- backsolve(factor, forwardsolve(t(factor), xy[support, , drop = FALSE]))
      }
      beta[support] <- drop(cache[[key]] %*% gamma)
    }
    beta
  }
}

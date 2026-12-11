# Source pooling within the dominant candidate is distinct from aggregation
# of candidate coefficient estimates. Ties retain the first candidate in the
# authors' order after duplicate coefficient vectors have been removed.
candidate_source_weights <- function(sources, source_sizes) {
  stopifnot(length(source_sizes) > 0L, all(is.finite(source_sizes)),
            all(source_sizes > 0), !anyDuplicated(sources),
            all(sources %in% seq_along(source_sizes)))
  weights <- numeric(length(source_sizes))
  if (length(sources)) weights[sources] <- source_sizes[sources] / sum(source_sizes[sources])
  weights
}

dominant_source_weights <- function(candidate_sets, effective_weights, source_sizes) {
  stopifnot(length(candidate_sets) == length(effective_weights),
            all(is.finite(effective_weights)), all(effective_weights >= 0),
            abs(sum(effective_weights) - 1) < 1e-10)
  selected <- which.max(effective_weights)
  list(index = selected, sources = candidate_sets[[selected]],
       weights = candidate_source_weights(candidate_sets[[selected]], source_sizes),
       target_only = !length(candidate_sets[[selected]]))
}

trans_lasso_source_summary <- function(candidate_sets, effective_weights, source_sizes) {
  stopifnot(length(candidate_sets) == 2L, length(effective_weights) == 2L)
  dominant <- Map(function(sets, weights) dominant_source_weights(sets, weights, source_sizes),
                  candidate_sets, effective_weights)
  fold_weights <- do.call(rbind, lapply(dominant, `[[`, "weights"))
  # A target-only dominant candidate remains a zero row. Do not renormalize.
  list(weights = colMeans(fold_weights), fold_weights = fold_weights,
       dominant = dominant, source_sizes = source_sizes,
       candidate_sets = candidate_sets, effective_weights = effective_weights,
       tie_break = "First candidate in retained authors' order among exact maxima")
}

# Track the convex weights induced by the authors' smoothed coefficient update.
# This is a diagnostic replay; the estimator still uses the original agg.fun.
trans_lasso_aggregation_weights <- function(B, X.test, y.test, total.step = 10L,
                                           selection = FALSE) {
  if (selection) {
    index <- which.min(colSums((y.test - X.test %*% B)^2))
    theta <- numeric(ncol(B)); theta[index] <- 1
    return(list(terminal = theta, effective = theta, iterations = 0L,
                beta = as.numeric(B %*% theta)))
  }
  theta <- exp(-colSums((y.test - X.test %*% B)^2) / 2)
  theta <- theta / sum(theta)
  effective <- previous <- theta
  beta <- as.numeric(B %*% theta)
  for (step in seq_len(total.step)) {
    theta <- exp(-colSums((y.test - X.test %*% B)^2) / 2 +
      colSums((as.vector(X.test %*% beta) - X.test %*% B)^2) / 8)
    theta <- theta / sum(theta)
    beta <- as.numeric(B %*% theta * 1/4 + 3/4 * beta)
    effective <- theta * 1/4 + 3/4 * effective
    if (sum(abs(theta - previous)) < 1e-3) break
    previous <- theta
  }
  stopifnot(all(is.finite(effective)), all(effective >= 0),
            abs(sum(effective) - 1) < 1e-10,
            max(abs(as.numeric(B %*% effective) - beta)) < 1e-10)
  list(terminal = theta, effective = effective, iterations = step, beta = beta)
}

# Reconstruct candidate coefficients using the saved penalty constants, without
# repeating cross-validation or changing any saved fit. The original authors'
# code supplies ranking, pooling, thresholding, duplicate removal and aggregation.
reconstruct_trans_lasso_weights <- function(dat, saved, reference_path) {
  reference <- new.env(parent = globalenv())
  sys.source(reference_path, envir = reference)
  original_lasso <- reference$las.kA
  original_aggregation <- reference$agg.fun
  X <- do.call(rbind, c(list(dat$X0), dat$X_sources))
  y <- c(dat$y0, unlist(dat$y_sources, use.names = FALSE))
  n0 <- nrow(dat$X0)
  source_sizes <- vapply(dat$X_sources, nrow, integer(1))
  n_vec <- c(n0, source_sizes)
  third <- floor(n0 / 3)
  heldout <- list(seq_len(third), seq.int(n0 - third + 1L, n0))
  sets <- effective <- terminal <- betas <- iterations <- list()
  for (fold in 1:2) {
    candidates <- coefficients <- list()
    calls <- 0L
    aggregation <- NULL
    reference$las.kA <- function(X, y, A0, n.vec, lam.const = NULL, l1 = TRUE) {
      if (!length(A0)) {
        scale <- sqrt(2 * log(ncol(X)) / n.vec[1])
        grid <- seq(1, .1, length.out = 20) * scale
        lambda <- saved$penalty_constant[fold] * scale
        stopifnot(min(abs(grid - lambda)) < 1e-10)
        fit <- glmnet::glmnet(X[seq_len(n.vec[1]), ], y[seq_len(n.vec[1])], lambda = grid)
        result <- list(beta.kA = as.numeric(stats::coef(fit, s = lambda))[-1],
                       w.kA = NA, lam.const = saved$penalty_constant[fold])
      } else {
        stopifnot(!is.null(lam.const))
        result <- original_lasso(X, y, A0, n.vec, lam.const, l1)
      }
      candidates[[length(candidates) + 1L]] <<- as.integer(A0)
      coefficients[[length(coefficients) + 1L]] <<- result$beta.kA
      result
    }
    reference$agg.fun <- function(B, X.test, y.test, total.step = 10, selection = FALSE) {
      result <- original_aggregation(B, X.test, y.test, total.step, selection)
      calls <<- calls + 1L
      if (calls == 1L) {
        aggregation <<- trans_lasso_aggregation_weights(B, X.test, y.test, total.step, selection)
        stopifnot(max(abs(aggregation$beta - result$beta)) < 1e-10,
                  max(abs(aggregation$terminal - result$theta)) < 1e-10)
      }
      result
    }
    fit <- reference$Trans.lasso(X, y, n_vec, heldout[[fold]], l1 = TRUE)
    sets[[fold]] <- candidates[!duplicated(coefficients)]
    stopifnot(identical(sets[[fold]], saved$candidate_sets[[fold]]),
              max(abs(fit$theta.hat - saved$theta[[fold]])) < 1e-8)
    effective[[fold]] <- aggregation$effective
    terminal[[fold]] <- aggregation$terminal
    betas[[fold]] <- fit$beta.hat
    iterations[[fold]] <- aggregation$iterations
  }
  beta <- (betas[[1]] + betas[[2]]) / 2
  difference <- max(abs(beta - saved$beta))
  stopifnot(difference < 1e-8)
  result <- trans_lasso_source_summary(sets, effective, source_sizes)
  result$terminal_weights <- terminal
  result$iterations <- unlist(iterations)
  result$max_coefficient_difference <- difference
  result
}

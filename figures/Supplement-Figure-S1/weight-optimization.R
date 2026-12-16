# Repeat the original optimization in each fold. Continue from the last iterate
# only if the weights fail the same feasibility check used by TransAW.
learn_weights <- function(x, y, stacked, sizes, source_map, cfg) {
  objective <- function(weights) {
    weight_criterion(project_simplex(weights), x, y, stacked, sizes, source_map, cfg)
  }

  cache <- new.env(parent = emptyenv())
  evaluate <- function(weights) {
    weights <- project_simplex(weights)
    key <- paste(round(weights, 8L), collapse = ",")
    if (is.null(cache[[key]])) cache[[key]] <- objective(weights)
    cache[[key]]
  }

  start <- project_simplex(source_map$gamma_pool)
  control <- list(xtol_rel = 1e-5, maxeval = 2400L)
  for (attempt in 1:3) {
    if (attempt <= 2L) {
      result <- nloptr::cobyla(
        x0 = start, fn = evaluate, lower = rep(0, length(start)), upper = rep(1, length(start)),
        hin = function(w) c(sum(w) - 1, 1 - sum(w)),
        control = control, deprecatedBehavior = FALSE
      )
      weights <- result$par
    } else {
      # Express the largest weight as one minus the sum of the others.
      largest <- which.max(start)
      remaining <- start[-largest]
      complete_weights <- function(w) {
        weights <- numeric(length(start))
        weights[-largest] <- w
        weights[largest] <- 1 - sum(w)
        weights
      }
      control$tol_constraints_ineq <- 1e-10
      result <- nloptr::cobyla(
        x0 = remaining, fn = function(w) evaluate(complete_weights(w)),
        lower = rep(0, length(remaining)), upper = rep(1, length(remaining)),
        hin = function(w) sum(w) - 1, control = control, deprecatedBehavior = FALSE
      )
      weights <- complete_weights(result$par)
    }

    if (any(!is.finite(weights)) || all(weights <= 0)) stop("No valid starting weights for COBYLA.")
    violation <- abs(sum(weights) - 1) + sum(pmax(-weights, 0))
    start <- project_simplex(weights)
    if (result$convergence >= 0 && violation <= 1e-6) {
      value <- objective(start)
      stopifnot(is.finite(value))
      return(list(gamma = start, objective = value, status = result$message))
    }
    control <- list(xtol_rel = 1e-7, maxeval = 9600L, tol_constraints_ineq = c(1e-10, 1e-10))
  }
  stop("COBYLA could not find feasible weights of sources.")
}

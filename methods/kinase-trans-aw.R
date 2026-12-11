# Continue an infeasible numerical solution without changing the data or objective.
fit_kinase_trans_aw <- function(target, sources, seed = 20261118L) {
  local <- new.env(parent = asNamespace("TransAW"))
  attempts <- list()
  local$learn_weights <- function(x, y, stacked, sizes, source_map, cfg) {
    pooled <- source_map$gamma_pool
    objective <- function(gamma) {
      weight_criterion(project_simplex(gamma), x, y, stacked, sizes, source_map, cfg)
    }
    if (length(pooled) == 1L) return(list(gamma = 1, objective = objective(1), status = "single source"))
    cache <- new.env(parent = emptyenv())
    evaluate <- function(gamma) {
      gamma <- project_simplex(gamma)
      key <- paste(round(gamma, 8L), collapse = ",")
      if (is.null(cache[[key]])) cache[[key]] <- objective(gamma)
      cache[[key]]
    }
    initial <- project_simplex(pooled)
    control <- list(xtol_rel = 1e-5, maxeval = 2400L)
    for (attempt in 1:3) {
      opt <- nloptr::cobyla(x0 = initial, fn = evaluate,
        lower = rep(0, length(pooled)), upper = rep(1, length(pooled)),
        hin = function(w) c(sum(w) - 1, 1 - sum(w)),
        control = control, deprecatedBehavior = FALSE)
      violation <- abs(sum(opt$par) - 1) + sum(pmax(-opt$par, 0))
      feasible <- opt$convergence >= 0 && all(is.finite(opt$par)) && violation <= 1e-6
      local$attempts[[length(local$attempts) + 1L]] <- list(control = control,
        initial = initial, result = opt, feasible = feasible)
      if (feasible) {
        gamma <- project_simplex(opt$par)
        return(list(gamma = gamma, objective = objective(gamma), status = opt$message))
      }
      if (any(!is.finite(opt$par))) stop("The estimated weights of sources are not finite.")
      initial <- project_simplex(opt$par)
      control <- list(xtol_rel = if (attempt == 1L) 1e-8 else 1e-10,
                      maxeval = 10000L, tol_constraints_ineq = rep(1e-10, 2))
    }
    stop("Weights of sources did not meet the simplex tolerance after numerical continuation.")
  }
  local$local <- local
  local$attempts <- attempts
  environment(local$learn_weights) <- local
  estimator <- TransAW::TransAW
  environment(estimator) <- local
  fit <- estimator(data = target, sources = sources, shared_design = TRUE,
                   seed = seed, coordinates = "weights")
  fit$optimizer_attempts <- local$attempts
  fit
}

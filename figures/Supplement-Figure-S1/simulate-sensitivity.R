source("figures/Main-Figure-1/simulation-design.R")
source("figures/Main-Figure-1/target-lasso.R")

# Reuse the data and cross-validation folds as the penalty multiplier changes.
sensitivity_replication <- function(n, m, h, replication,
                                    multipliers = c(0, .0025, .005, .01, .02, .05, .1),
                                    fold_weights = NULL) {
  settings <- simulation_settings(n, h)
  sample_data <- generate_simulation_data(replication, m, settings)
  seed <- settings$seed + 1000L * replication + 10000000L * m
  target <- list(x = sample_data$X0, y = sample_data$y0)
  sources <- Map(function(x, y) list(x = x, y = y),
                 sample_data$X_sources, sample_data$y_sources)

  squared_error <- function(beta) {
    stopifnot(length(beta) == settings$p, all(is.finite(beta)))
    sum((beta - sample_data$beta0)^2)
  }

  if (!is.null(fold_weights)) {
    rows <- fold_weights$n == n & fold_weights$m == m &
            fold_weights$h == h & fold_weights$rep == replication
    weights <- fold_weights[rows, ]
    index <- match(multipliers, weights$multiplier)
    stopifnot(!anyNA(index), !anyDuplicated(weights$multiplier))
    fold_weights <- weights$weights[index]
  }

  trans_aw_error <- function(i) {
    model <- TransAW::TransAW(
      data = target, sources = sources, seed = seed + 1L,
      multiplier = multipliers[i], coordinates = "log_weights",
      fold_weights = if (is.null(fold_weights)) NULL else fold_weights[[i]]
    )
    squared_error(model$coefficients)
  }

  errors <- vapply(seq_along(multipliers), trans_aw_error, numeric(1))
  target_beta <- lasso_cv(target$x, target$y, seed + 2L)
  list(
    trans_aw = data.frame(n, m, h, rep = replication, multiplier = multipliers, error = errors),
    target_lasso = data.frame(n, m, rep = replication, error = squared_error(target_beta))
  )
}

simulate_sensitivity <- function(source_sizes = c(100, 300), source_counts = c(5, 10, 15, 20),
                                 heterogeneity_levels = c(2, 4, 6), replications = 1:200,
                                 fold_weights = NULL) {
  mode <- if (is.null(fold_weights)) "estimated-weights" else "saved-weights"
  folder <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "Supplement-Figure-S1", mode)
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)

  # Save each completed replication so an interrupted run can resume.
  run_replication <- function(n, m, h, replication) {
    path <- file.path(folder, sprintf("n%d-m%d-h%d-rep%03d.rds", n, m, h, replication))
    if (file.exists(path)) return(readRDS(path))
    result <- sensitivity_replication(n, m, h, replication, fold_weights = fold_weights)
    temporary <- tempfile(tmpdir = folder)
    saveRDS(result, temporary)
    if (!file.rename(temporary, path)) stop("Could not save ", path)
    result
  }

  design <- expand.grid(n = source_sizes, m = source_counts, h = heterogeneity_levels,
                        replication = replications)
  results <- with(design, Map(run_replication, n, m, h, replication))
  trans_aw <- do.call(rbind, lapply(results, "[[", "trans_aw"))
  target <- do.call(rbind, lapply(results, "[[", "target_lasso"))

  # The same target-only estimate appears at all three heterogeneity levels.
  list(trans_aw = trans_aw, target_lasso = unique(target))
}

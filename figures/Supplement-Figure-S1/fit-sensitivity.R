source("figures/Main-Figure-1/fit-simulation.R")

# Only the weight-penalty multiplier changes; the data, folds and fitting seed stay fixed.
fit_sensitivity <- function(n, sources = c(5, 10, 15, 20), replications = 1:200) {
  multipliers <- c(0, .0025, .005, .01, .02, .05, .1)
  fits <- target <- list()
  for (m in sources) {
    for (rep in replications) {
      baseline <- simulation_fit(n, m, rep, "Target-lasso")
      if (baseline$status != "complete") stop(baseline$message)
      target[[length(target) + 1L]] <- data.frame(n_k = n, m = m, rep = rep, error = baseline$error)
      for (value in multipliers) {
        record <- simulation_fit(n, m, rep, "Trans-AW", multiplier = value)
        if (record$status != "complete") stop(record$message)
        fits[[length(fits) + 1L]] <- data.frame(n_k = n, m = m, rep = rep,
          multiplier = value, error = record$error)
      }
    }
  }
  list(fits = do.call(rbind, fits), target = do.call(rbind, target),
       settings = simulation_settings(n))
}

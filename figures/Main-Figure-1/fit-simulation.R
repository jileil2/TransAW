library(TransAW)
source("figures/Main-Figure-1/simulation-design.R")
source("figures/Main-Figure-1/target-lasso.R")
source("figures/Main-Figure-1/trans-lasso.R")
source("figures/Main-Figure-1/riw-tl.R")

# One file per method and replication lets a long run resume without refitting.
simulation_fit <- function(n, m, rep, method, multiplier = .01) {
  settings <- simulation_settings(n)
  folder <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "simulation-one-se")
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  suffix <- if (method == "Trans-AW") paste0("-c", format(multiplier, scientific = FALSE, trim = TRUE)) else ""
  path <- file.path(folder, sprintf("n%d-m%02d-rep%03d-%s%s.rds", n, m, rep, method, suffix))
  if (file.exists(path)) return(readRDS(path))

  dat <- generate_simulation_data(rep, m, settings)
  seed <- settings$seed + 1000L * rep + 10000000L * m
  record <- tryCatch({
    fit <- switch(method,
      "Trans-AW" = TransAW(data = list(x = dat$X0, y = dat$y0),
        sources = Map(function(x, y) list(x = x, y = y), dat$X_sources, dat$y_sources),
        multiplier = multiplier, seed = seed + 1L, coordinates = "log_weights"),
      "Target-lasso" = list(beta = lasso_cv(dat$X0, dat$y0, seed + 2L)),
      "Trans-lasso" = fit_trans_lasso_reference(dat, seed + 3L),
      "RIW-TL" = riw_fit(dat, seed + 4L),
      stop("Unknown method: ", method))
    beta <- if (method == "Trans-AW") coef(fit) else fit$beta
    stopifnot(length(beta) == settings$p, all(is.finite(beta)))
    list(status = "complete", fit = fit, error = sum((beta - dat$beta0)^2),
         mass = if (method == "Trans-AW") fit$weights else fit$mass)
  }, error = function(e) list(status = "failed", message = conditionMessage(e)))
  record$settings <- settings
  record$n <- n
  record$m <- m
  record$rep <- rep
  record$method <- method
  record$multiplier <- multiplier
  record$groups <- dat$groups
  record$seed <- seed
  temporary <- tempfile(tmpdir = folder)
  saveRDS(record, temporary)
  if (!file.rename(temporary, path)) stop("Could not save ", path)
  record
}

simulation_fits <- function(n, component, sources = c(5, 10, 15, 20), replications = 1:200) {
  component <- match.arg(component, c("errors", "weights"))
  methods <- c("Trans-AW", "Target-lasso", "Trans-lasso", "RIW-TL")
  rows <- list()
  for (m in sources) {
    for (rep in replications) {
      for (method in methods) {
        record <- simulation_fit(n, m, rep, method)
        if (record$status != "complete") {
          stop(method, " failed for n=", n, ", m=", m, ", replication=", rep,
               ": ", record$message, ". The failed record is saved.")
        }
        if (component == "errors") {
          rows[[length(rows) + 1L]] <- data.frame(n = n, m = m, rep = rep,
            method = method, coef_error = record$error)
        } else if (method != "Target-lasso") {
          rows[[length(rows) + 1L]] <- data.frame(n = n, m = m, rep = rep,
            method = method, source = seq_len(m), group = record$groups,
            mass = record$mass, source_n = n,
            source_weight_definition = if (method == "Trans-lasso") "dominant candidate" else "estimated")
        }
      }
    }
  }
  do.call(rbind, rows)
}

library(TransAW)
source("tables/Main-Table-2/kinase-design.R")
source("tables/Main-Table-2/kinase-trans-lasso.R")
source("figures/Main-Figure-1/target-lasso.R")
source("tables/Main-Table-2/kinase-trans-aw.R")
source("figures/Main-Figure-1/riw-tl.R")

fit_full_sample <- function() {
  folder <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "full-sample-one-se")
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  path <- file.path(folder, "fit.rds")
  if (file.exists(path)) return(readRDS(path))

  panel <- read.csv("data/kinase-inhibition.csv", check.names = FALSE)
  d <- prepare_kinases(panel)
  dat <- benchmark_input(d$target, d$sources)
  seed <- 20261118L
  aw <- fit_kinase_trans_aw(d$target, d$sources, seed)
  target <- lasso_cv(dat$X0, dat$y0, seed)
  tl <- fit_author_trans_lasso(dat, seed, return_sources = TRUE)
  riw <- riw_fit(dat, seed)

  weights <- data.frame(enzyme = kinases, trans_aw = aw$weights,
                       trans_lasso = selected_source_weights(tl)$weights, riw_tl = riw$mass)

  # Express coefficients on the original binary-predictor scale.
  beta <- matrix(0, 256, 4, dimnames = list(paste0("bit", 1:256),
                  c("target_only", "trans_aw", "trans_lasso", "riw_tl")))
  beta[d$retained_predictors, ] <- cbind(target, coef(aw), tl$beta, riw$beta) *
                                  d$sd / d$predictor_scale
  intercept <- d$mean - drop(colMeans(panel[paste0("bit", 1:256)]) %*% beta)
  fit <- list(coefficients = beta, intercept = intercept, source_weights = weights,
              trans_lasso_diagnostics = tl$source_summary,
              seed = seed, n = nrow(panel), p = 256L,
              retained_predictors = d$retained_predictors)
  temporary <- tempfile(tmpdir = folder)
  saveRDS(fit, temporary)
  if (!file.rename(temporary, path)) stop("Could not save ", path)
  fit
}

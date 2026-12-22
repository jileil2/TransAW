library(TransAW)
source("tables/Main-Table-2/kinase-design.R")
source("figures/Main-Figure-1/target-lasso.R")
source("tables/Main-Table-2/kinase-trans-aw.R")
source("figures/Main-Figure-1/riw-tl.R")
source("tables/Main-Table-2/kinase-trans-lasso.R")

fit_split <- function(i, panel, partitions) {
  d <- prepare_split(panel, partitions[partitions$split == i, ])
  seed <- 20261118L
  fit <- fit_kinase_trans_aw(d$target, d$sources, seed)
  predict_target <- function(beta) d$mean + d$sd * drop(d$newx %*% beta)
  dat <- benchmark_input(d$target, d$sources)
  target <- lasso_cv(dat$X0, dat$y0, seed)
  tl <- fit_author_trans_lasso(dat, seed, return_sources = TRUE)
  selected <- t(tl$source_summary$fold_weights > 0)

  # Record a failed RIW fit as missing. All other methods still count on this split.
  riw <- tryCatch(riw_fit(dat, seed), error = function(e) {
    message("RIW-TL on split ", i, ": ", conditionMessage(e))
    list(beta = rep(NA_real_, ncol(dat$X0)), mass = rep(NA_real_, length(kinases)),
         error = conditionMessage(e))
  })
  p <- data.frame(split = i, compound = d$compounds, observed = d$observed,
                  target = predict_target(target), trans_lasso = predict_target(tl$beta),
                  riw = predict_target(riw$beta), trans_aw = predict_target(coef(fit)))
  w <- data.frame(split = i, source = kinases, fold_A = fit$fold_weights[1, ],
                  fold_B = fit$fold_weights[2, ], selected_A = selected[, 1],
                  selected_B = selected[, 2], trans_lasso = tl$source_summary$weights,
                  riw = riw$mass)
  list(predictions = p, weights = w, trans_lasso_diagnostics = tl$source_summary,
       riw_error = riw$error)
}

kinase_fits <- function(component, splits = 1:100) {
  component <- match.arg(component, c("predictions", "weights"))
  stopifnot(length(splits) > 0L, all(splits %in% 1:100), !anyDuplicated(splits))
  panel <- read.csv("data/kinase-inhibition.csv", check.names = FALSE)
  partitions <- read.csv("data/preparation/scaffold-splits.csv.gz")
  folder <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "kinase-fits-one-se")
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  records <- lapply(splits, function(i) {
    path <- file.path(folder, sprintf("split-%03d.rds", i))
    if (file.exists(path)) {
      fit <- readRDS(path)
    } else {
      fit <- fit_split(i, panel, partitions)
      temporary <- tempfile(tmpdir = folder)
      saveRDS(fit, temporary)
      if (!file.rename(temporary, path)) stop("Could not save ", path)
    }
    fit[[component]]
  })
  do.call(rbind, records)
}

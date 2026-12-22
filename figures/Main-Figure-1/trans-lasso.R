# Li, Cai and Li's implementation and two-fit simulation example.
source("figures/Main-Figure-1/trans-lasso-weights.R")
tl_reference <- NULL
load_tl_reference <- function() {
  folder <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "reference")
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  path <- file.path(folder, "trans-lasso-285009e.R")
  if (!file.exists(path)) {
    download.file("https://raw.githubusercontent.com/saili0103/TransLasso/285009edf3e638567474108f823adcc1dc6c7c4a/TransLasso-functions.R",
                  path, mode = "wb")
  }
  stopifnot(unname(tools::md5sum(path)) == "b37cc462f1af08c3b3ee61476e21eef8")
  env <- new.env(parent = globalenv())
  sys.source(path, envir = env)
  original_lasso <- env$las.kA
  env$las.kA <- function(X, y, A0, n.vec, lam.const = NULL, l1 = TRUE) {
    if (length(A0)) return(original_lasso(X, y, A0, n.vec, lam.const, l1))
    rows <- seq_len(n.vec[1])
    scale <- sqrt(2 * log(ncol(X)) / n.vec[1])
    cv <- glmnet::cv.glmnet(X[rows, ], y[rows], nfolds = 8,
                           lambda = seq(1, .1, length.out = 20) * scale)
    # The authors reuse this constant in pooling and target adjustment.
    list(beta.kA = as.numeric(predict(cv, s = "lambda.1se", type = "coefficients"))[-1],
         w.kA = NA, lam.const = cv$lambda.1se / scale)
  }
  env
}

fit_trans_lasso_reference_one <- function(dat, I_til) {
  if (is.null(tl_reference)) tl_reference <<- load_tl_reference()
  candidates <- list()
  coefficients <- list()
  penalty_constant <- NULL
  aggregation_calls <- 0L
  effective <- NULL

  # Record source sets without changing any arguments or fitted coefficients.
  # Keep the same candidates as the authors after removing duplicate fits.
  ref <- new.env(parent = tl_reference)
  ref$las.kA <- function(X, y, A0, n.vec, lam.const = NULL, l1 = TRUE) {
    fit <- tl_reference$las.kA(X, y, A0, n.vec, lam.const = lam.const, l1 = l1)
    candidates[[length(candidates) + 1L]] <<- as.integer(A0)
    coefficients[[length(coefficients) + 1L]] <<- fit$beta.kA
    if (!length(A0)) penalty_constant <<- fit$lam.const
    fit
  }
  ref$Trans.lasso <- tl_reference$Trans.lasso
  environment(ref$Trans.lasso) <- ref
  ref$agg.fun <- function(B, X.test, y.test, total.step = 10, selection = FALSE) {
    result <- tl_reference$agg.fun(B, X.test, y.test, total.step, selection)
    aggregation_calls <<- aggregation_calls + 1L
    if (aggregation_calls == 1L) {
      replay <- trans_lasso_aggregation_weights(B, X.test, y.test, total.step, selection)
      stopifnot(max(abs(result$beta - replay$beta)) < 1e-10,
                max(abs(result$theta - replay$terminal)) < 1e-10)
      effective <<- replay$effective
    }
    result
  }
  X <- do.call(rbind, c(list(dat$X0), dat$X_sources))
  y <- c(dat$y0, unlist(dat$y_sources, use.names = FALSE))
  n_vec <- c(nrow(dat$X0), vapply(dat$X_sources, nrow, integer(1)))
  fit <- ref$Trans.lasso(X = X, y = y, n.vec = n_vec, I.til = I_til, l1 = TRUE)
  fit$candidate_sets <- candidates[!duplicated(coefficients)]
  fit$penalty_constant <- penalty_constant
  fit$effective_weights <- effective
  fit
}

fit_trans_lasso_reference <- function(dat, seed) {
  set.seed(seed)
  n0 <- nrow(dat$X0)
  m <- length(dat$X_sources)

  # The published example holds out the first and last thirds in two fits.
  # Each fit uses the other two thirds for estimation, then Q-aggregation
  # on the held-out third. The final coefficient is their average.
  n_third <- floor(n0 / 3)
  A <- seq_len(n_third)
  B <- seq.int(n0 - n_third + 1L, n0)
  fit_A <- fit_trans_lasso_reference_one(dat, I_til = A)
  fit_B <- fit_trans_lasso_reference_one(dat, I_til = B)

  beta <- 0.5 * (as.numeric(fit_A$beta.hat) + as.numeric(fit_B$beta.hat))
  source_summary <- trans_lasso_source_summary(
    list(fit_A$candidate_sets, fit_B$candidate_sets),
    list(fit_A$effective_weights, fit_B$effective_weights),
    vapply(dat$X_sources, nrow, integer(1)))
  list(beta = beta, mass = source_summary$weights,
       source_summary = source_summary,
       effective_theta = list(fold_A = fit_A$effective_weights, fold_B = fit_B$effective_weights),
       penalty_constant = c(fit_A$penalty_constant, fit_B$penalty_constant),
       theta = list(fold_A = fit_A$theta.hat, fold_B = fit_B$theta.hat),
       rank = list(fold_A = fit_A$rank.pi, fold_B = fit_B$rank.pi),
       candidate_sets = list(fold_A = fit_A$candidate_sets, fold_B = fit_B$candidate_sets))
}

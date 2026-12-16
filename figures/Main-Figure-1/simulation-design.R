group_labels <- function(m) {
  if (m %% 5L != 0L) stop("m must be a multiple of 5 for the 2:2:1 group ratio.")
  c(
    rep("compatible", 2L * m / 5L),
    rep("mildly compatible", 2L * m / 5L),
    rep("non-compatible", m / 5L)
  )
}

fixed_sparse_directions <- function(m, p, h_delta, seed) {
  old_seed_exists <- exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
  old_seed <- if (old_seed_exists) get(".Random.seed", envir = .GlobalEnv) else NULL
  on.exit({
    if (old_seed_exists) {
      assign(".Random.seed", old_seed, envir = .GlobalEnv)
    } else if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) {
      rm(".Random.seed", envir = .GlobalEnv)
    }
  }, add = TRUE)
  set.seed(seed + 1000L * m)
  U <- matrix(0, nrow = m, ncol = p)
  for (k in seq_len(m)) {
    supp <- sample.int(p, h_delta)
    signs <- sample(c(-1, 1), h_delta, replace = TRUE)
    U[k, supp] <- signs / sqrt(h_delta)
  }
  U
}

make_beta0 <- function(p, s0) {
  beta0 <- rep(0, p)
  beta0[seq_len(s0)] <- 0.3
  beta0
}

# The same data and sparse source directions are reused across methods.
simulation_settings <- function(n, h = 6) {
  list(seed = 20261209L, p = 500L, n0 = 150L, s0 = 16L, n_k = n,
       h = h, c1 = .1, c2 = h / 3, c3 = 2 * h / 3)
}

generate_simulation_data <- function(rep, m, settings) {
  p <- settings$p
  n0 <- settings$n0
  n <- settings$n_k
  rn <- sqrt(settings$s0 * log(p) / n0)
  groups <- group_labels(m)
  distances <- c(compatible = settings$c1 * rn,
                 "mildly compatible" = settings$c2 * sqrt(rn),
                 "non-compatible" = settings$c3)
  directions <- fixed_sparse_directions(m, p, 6L, settings$seed)
  beta0 <- make_beta0(p, settings$s0)
  a <- unname(distances[groups])
  source_betas <- sweep(directions * a, 2, beta0, "+")

  set.seed(settings$seed + 100000L * rep + 1000L * m)
  X0 <- matrix(rnorm(n0 * p), n0, p)
  y0 <- drop(X0 %*% beta0) + rnorm(n0)
  X_sources <- y_sources <- vector("list", m)
  for (k in seq_len(m)) {
    X_sources[[k]] <- matrix(rnorm(n * p), n, p)
    y_sources[[k]] <- drop(X_sources[[k]] %*% source_betas[k, ]) + rnorm(n)
  }
  list(X0 = X0, y0 = y0, X_sources = X_sources, y_sources = y_sources,
       beta0 = beta0, groups = groups, a = a, rn = rn)
}

library(TransAW)

set.seed(614)
p <- 90L
cohort <- function(n, beta, noise) {
  x <- matrix(rnorm(n * p), n, p)
  list(x = x, y = drop(x %*% beta) + rnorm(n, sd = noise))
}
beta <- c(1, -1, rep(0, p - 2L))
target <- cohort(45, beta, 1)
sources <- list(near = cohort(40, beta, 0.2), far = cohort(40, -beta, 3))
internal <- function(name) get(name, asNamespace("TransAW"))
stacked <- internal("stack_sources")(lapply(sources, `[[`, "x"),
                                     lapply(sources, `[[`, "y"))
cfg <- list(p = p, nfolds = 3L)
map <- internal("select_trans_aw_source_map")(stacked, c(40, 40), cfg, seed = 19L)

# Compare against separate cv.glmnet fits with the same folds at each allocation.
set.seed(19L)
foldid <- sample(rep(1:3, length.out = nrow(stacked$X)))
allocations <- list(c(0.95, 0.05), c(0.05, 0.95), c(0.5, 0.5))
paths <- lapply(allocations, function(gamma) {
  actual <- internal("fit_source_path")(gamma, stacked, map, cfg)
  reference <- glmnet::cv.glmnet(stacked$X, stacked$y,
    weights = pmax(gamma[stacked$source_id] / 40, 1e-8),
    foldid = foldid, nfolds = 3L, intercept = FALSE, standardize = FALSE)
  support <- which(abs(as.numeric(coef(reference, s = "lambda.1se"))[-1]) > 1e-8)
  stopifnot(isTRUE(all.equal(actual$lambda, reference$lambda.1se)),
            identical(actual$support, support))
  actual
})
stopifnot(length(unique(vapply(paths, `[[`, numeric(1), "lambda"))) > 1L,
          identical(paths[[1]], internal("fit_source_path")(allocations[[1]], stacked, map, cfg)))

# Final penalties and supports must correspond to each fold's final weights.
w <- rbind(A_to_B = allocations[[1]], B_to_A = allocations[[2]])
colnames(w) <- names(sources)
fit <- TransAW(data = target, sources = sources, fold_weights = w, nfolds = 3L,
               seed = 19L, coordinates = "log_weights")
stopifnot(isTRUE(all.equal(unname(fit$source_lambda),
                           vapply(paths[1:2], `[[`, numeric(1), "lambda"))),
          identical(unname(fit$source_support), lapply(paths[1:2], `[[`, "support")),
          all(is.finite(coef(fit))))

# The shared-design shortcut must use the same newly selected supports.
shared <- sources
shared[[2]]$x <- shared[[1]]$x
shared[[2]]$y <- -drop(shared[[1]]$x %*% beta) + rnorm(40, sd = 3)
ordinary <- TransAW(data = target, sources = shared, fold_weights = w,
                    seed = 19L, nfolds = 3L)
fast <- TransAW(data = target, sources = shared, fold_weights = w,
                seed = 19L, nfolds = 3L, shared_design = TRUE)
stopifnot(identical(ordinary$source_support, fast$source_support),
          identical(ordinary$source_lambda, fast$source_lambda),
          isTRUE(all.equal(coef(ordinary), coef(fast), tolerance = 1e-7)))

# Check the target adjustment against an independent one-SE residual regression.
source_beta <- beta / 2
set.seed(37L)
foldid <- sample(rep(1:3, length.out = nrow(target$x)))
reference <- glmnet::cv.glmnet(target$x, target$y - drop(target$x %*% source_beta),
  foldid = foldid, nfolds = 3L, intercept = FALSE, standardize = FALSE)
adjusted <- internal("fit_adjustment")(target$x, target$y, source_beta, cfg, seed = 37L)
stopifnot(isTRUE(all.equal(adjusted,
  source_beta + as.numeric(coef(reference, s = "lambda.1se"))[-1])))

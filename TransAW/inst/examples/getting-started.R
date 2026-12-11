library(TransAW)

set.seed(42)
simulate_sample <- function(n, slopes) {
  x <- matrix(rnorm(n * length(slopes)), nrow = n)
  colnames(x) <- paste0("x", seq_along(slopes))
  data.frame(y = as.numeric(x %*% slopes + rnorm(n)), x)
}
target <- simulate_sample(90, c(1, -1, 0, 0))
sources <- list(similar = simulate_sample(100, c(1, -1, 0, 0)),
                shifted = simulate_sample(70, c(-1, 1, 1, 0)))
fit <- TransAW(y ~ . - 1, data = target, sources = sources, seed = 42)
print(summary(fit))
print(coef(fit))
print(predict(fit, newdata = target[1:3, -1]))
plot(fit)

# Figure 1

Mean squared coefficient error and relative efficiency over 200 replications. Source sample sizes are 100 and 300; the number of sources is 5, 10, 15, or 20. The target has 150 observations, 500 predictors, and 16 nonzero coefficients of 0.3.

The compatible, mildly compatible, and non-compatible source groups have distances `0.1 * r_n`, `2 * sqrt(r_n)`, and `4`, where `r_n = sqrt(16 * log(500) / 150)`. Their proportions are 2:2:1. Each source direction has six nonzero coordinates and remains fixed across replications. Source panels for different values of `m` are not nested.

`Main-Figure-1.rds` contains all 6,400 coefficient errors. Relative efficiency is the ratio of mean errors, with target-only lasso in the numerator. Its pointwise 95% Monte Carlo intervals use the paired delta method on the log-ratio scale.

From the repository root:

```sh
Rscript figures/Main-Figure-1/Main-Figure-1-from-rds.R
```

## Simulations

To refit the full study:

```sh
Rscript figures/Main-Figure-1/Main-Figure-1.R
```

For a smaller run:

```r
source("figures/Main-Figure-1/fit-simulation.R")
errors <- simulation_fits(100, "errors", sources = 5, replications = 1:2)
```

`simulation_fit()` runs and saves one method for one replication. The settings, generated data, fitting seeds, and one-SE rules are shared with the penalty-sensitivity analysis. A failed fit is saved with its error message and is not replaced or omitted from a summary.

The first ten replications were used when choosing `c2 = 2`. Use `subset(errors, rep > 10)` to summarize the additional 190 replications separately.

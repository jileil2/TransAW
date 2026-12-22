# Figure S1. Sensitivity to the penalty on the weights of sources

[Figure S1](Supplement-Figure-S1.pdf) examines how the penalty multiplier affects mean squared coefficient error in the 24 settings of [Figure 1](../Main-Figure-1/). Halving or doubling the default multiplier of 0.01 changed the mean squared coefficient error by at most 6.8%. The [numerical summary](coefficient-error.csv) gives the percentage change relative to the default in each setting.

Each panel compares Trans-AW with target-only LASSO over 200 replications. Within a replication, we kept the simulated data and cross-validation folds fixed and estimated the weights separately for each multiplier.

To draw the figure from the [saved errors](Supplement-Figure-S1.rds), run

```sh
Rscript figures/Supplement-Figure-S1/Supplement-Figure-S1.R
```

After [installing the dependencies](../../README.md#refit-the-analyses), add `--recompute` to estimate the coefficients using the [saved weights](fold-weights.rds) or `--refit` to estimate both the weights and the coefficients.

To examine one replication at the default multiplier, use

```r
source("figures/Supplement-Figure-S1/simulate-sensitivity.R")
weights <- readRDS("figures/Supplement-Figure-S1/fold-weights.rds")
sensitivity_replication(n = 100, m = 5, h = 2, replication = 1,
                        multipliers = 0.01, fold_weights = weights)
```

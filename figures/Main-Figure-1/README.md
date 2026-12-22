# Figure 1. Estimation error and relative efficiency

[Figure 1](Main-Figure-1.pdf) compares five estimators across 24 settings, with 200 Monte Carlo replications per setting. We varied the number of sources (5, 10, 15, or 20), the sample size per source (100 or 300), and the heterogeneity level (2, 4, or 6). The target sample comprised 150 observations and 500 predictors, with 16 nonzero coefficients equal to 0.3.

The upper panels show [mean squared coefficient error](coefficient-error.csv). The lower panels show [relative efficiency](relative-efficiency.csv), calculated by dividing the mean squared coefficient error of target-only LASSO by that of each method. Values above one favor transfer learning. The variant labeled “Trans-AW (no orth.)” uses the full target sample and omits both orthogonalization and cross-fitting.

Error bars give pointwise 95% Monte Carlo confidence intervals. For relative efficiency, we used the paired delta method on the log scale.

## Reproduce the figure

To plot all 24 settings from the [saved results](Main-Figure-1.rds), run

```sh
Rscript figures/Main-Figure-1/Main-Figure-1-from-rds.R
```

## Simulation design

Compatible, mildly compatible, and non-compatible sources occur in the ratio 2:2:1. Their coefficient vectors differ from the target by Euclidean distances of `0.1 * r_n`, `(h / 3) * sqrt(r_n)`, and `2 * h / 3`, respectively, where `r_n = sqrt(16 * log(500) / 150)`. Each perturbation has six nonzero coordinates and a fixed direction across replications. The source sets vary with the number of sources and are not nested.

The [simulation script](Main-Figure-1.R) repeats the comparison of Trans-AW, target-only LASSO, Trans-LASSO, and RIW-TL at `h = 6`. After [installing the dependencies](../../README.md#refit-the-analyses), run

```sh
Rscript figures/Main-Figure-1/Main-Figure-1.R
```

For a small example with five sources and two replications, use

```r
source("figures/Main-Figure-1/fit-simulation.R")
errors <- simulation_fits(100, "errors", sources = 5, replications = 1:2)
```

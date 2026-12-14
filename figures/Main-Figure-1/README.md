# Figure 1

Mean squared coefficient error and relative efficiency over 200 Monte Carlo replications in each of 24 settings. Columns show `h = 2, 4, 6`; rows within each block show source sample sizes of 100 and 300. The horizontal axis gives the number of sources: 5, 10, 15, or 20. The target has 150 observations, 500 predictors, and 16 nonzero coefficients of 0.3.

The compatible, mildly compatible, and non-compatible source groups have distances between source and target coefficient vectors of `0.1 * r_n`, `(h / 3) * sqrt(r_n)`, and `2 * h / 3`, where `r_n = sqrt(16 * log(500) / 150)`. Their proportions are 2:2:1. Each source perturbation direction has six nonzero coordinates and remains fixed across replications. The sets of sources for different values of `m` are not nested.

`Main-Figure-1.rds` contains all 24,000 squared coefficient errors, with columns `h`, `n`, `m`, `rep`, `method`, and `coef_error`. The display label “Trans-AW (no orth.)” identifies Trans-AW without orthogonalization; this variant also omits cross-fitting and uses the full target sample. Its internal identifier remains `Trans-AW (plug-in)`.

Relative efficiency is the ratio of mean squared coefficient errors, with target-only LASSO in the numerator. Error bars show pointwise 95% Monte Carlo intervals. Intervals for relative efficiency use the paired delta method on the log-ratio scale. The dotted line at one marks equal mean error.

## Reproduce the figure

From the repository root:

```sh
Rscript figures/Main-Figure-1/Main-Figure-1-from-rds.R
```

The script reads the saved results and writes the PDF, TikZ source, and numerical summaries to `results/Main-Figure-1/`. Set `TRANSAW_WORKDIR` to use another output directory. It requires `ggplot2`, `patchwork`, `tikzDevice`, and a TeX installation with `newtxtext` and `newtxmath`.

## Refit the original subset

The existing refitting entry point covers the four original methods at `h = 6`, where the mildly compatible and non-compatible distances are `2 * sqrt(r_n)` and `4`:

```sh
Rscript figures/Main-Figure-1/Main-Figure-1.R
```

For a smaller run:

```r
source("figures/Main-Figure-1/fit-simulation.R")
errors <- simulation_fits(100, "errors", sources = 5, replications = 1:2)
```

Each method and replication is saved separately so interrupted runs can resume. The complete 24-setting figure is reproduced from the supplied saved results using the first command above.

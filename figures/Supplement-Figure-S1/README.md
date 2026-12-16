# Figure S1. Sensitivity to the penalty on the weights of sources

[Figure S1](Supplement-Figure-S1.pdf) compares Trans-AW with target-only LASSO across the 24 simulation settings in [Figure 1](../Main-Figure-1/). The rows give the number of sources and the columns give the heterogeneity level. Circles and triangles correspond to 100 and 300 observations per source, respectively. The dashed line shows the mean squared coefficient error of target-only LASSO. The error bars and shaded band show pointwise 95% Monte Carlo confidence intervals based on 200 replications.

The default penalty multiplier is $c_\gamma = 0.01$. Halving or doubling it changed the mean squared coefficient error of Trans-AW by at most 6.8% across the 24 settings.

## Reproduce the figure

Run this command from the repository root with `ggplot2`, `tikzDevice`, and a TeX installation that includes `pdflatex`, TikZ, and `mathpazo`.

```sh
Rscript figures/Supplement-Figure-S1/Supplement-Figure-S1.R
```

The script reads the [saved squared coefficient errors](Supplement-Figure-S1.rds) and writes the PDF, TikZ source, and [numerical summary](coefficient-error.csv) to `results/Supplement-Figure-S1/`. Set `TRANSAW_WORKDIR` to change the output directory.

In the summary, `n` is the sample size per source, `m` is the number of sources, and `h` is the heterogeneity level. For Trans-AW, `percent_change` gives the percentage change in mean squared coefficient error relative to the default multiplier in the same setting. Positive values indicate higher error. Target-only LASSO uses the same target sample at every heterogeneity level and both source sample sizes.

## Repeat the simulations

Install the [local R package and dependencies](../../README.md#refit-the-analyses) first. The full study requires 33,600 Trans-AW estimates. For a single replication at the default multiplier, run the following in R.

```r
source("figures/Supplement-Figure-S1/simulate-sensitivity.R")
sensitivity_replication(n = 100, m = 5, h = 2, replication = 1L, multipliers = 0.01)
```

For this example, the original study code and the script above both gave a squared coefficient error of 0.2963 on macOS. The saved cluster result was 0.2536. The target-only LASSO result agreed in both environments. Use the saved results to reproduce the numerical summaries in the supplement.

To repeat the full study and draw the figure, run

```sh
Rscript figures/Supplement-Figure-S1/Supplement-Figure-S1.R --refit
```

Within each replication, Trans-AW estimates the weights of sources separately for each multiplier, keeping the data and folds fixed. Both LASSO penalties use the one-standard-error rule. If the optimizer returns infeasible weights, the script repeats the optimization with tighter numerical tolerances on the same data. It saves completed replications so an interrupted run can resume.

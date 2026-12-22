# Trans-AW

This repository contains the R package and reproducibility materials for *Adaptive Weighting of Sources in Transfer Learning for High-Dimensional Linear Regression*, by Jilei Lin, Mingrui Liu, Wenyi Wang, and Huixia Judy Wang.

Trans-AW uses the target data to learn how much information to borrow from each source. For a given set of weights, it selects predictors by weighted LASSO and estimates their coefficients by least squares. It chooses the weights by minimizing penalized prediction loss on the target data. Two-fold cross-fitting and a Neyman-orthogonal correction reduce the effect of estimating the weights. A sparse adjustment accounts for remaining differences between the target and the sources.

## R package

```r
install.packages("remotes")
remotes::install_github("jileil2/TransAW", subdir = "TransAW")
library(TransAW)
```

By default, Trans-AW selects both LASSO penalties by cross-validation using the one-standard-error rule (`lambda.1se`). As the weights change, it retunes the penalty for the source regression while keeping the cross-validation folds fixed. See the [package README](TransAW/README.md) for an example and [function documentation](TransAW/man/TransAW.Rd) for the arguments and fitted results.

## Reproduce the figures and tables

Run the commands below from the repository root. The scripts write their output to `results/` by default. Set `TRANSAW_WORKDIR` to choose another directory.

| Item | Contents |
| --- | --- |
| [Figure 1](figures/Main-Figure-1/) | Mean squared coefficient error and relative efficiency across 24 simulation settings, including Trans-AW without orthogonalization |
| [Figure 2](figures/Main-Figure-2/) | Test RMSE across scaffold-based training–test splits |
| [Figure 3](figures/Main-Figure-3/) | Inhibition profiles for the target and source kinases |
| [Figure 4](figures/Main-Figure-4/) | Molecular environments for the three largest absolute Trans-AW coefficients |
| [Table 1](tables/Main-Table-1/) | Effective source sample sizes across three heterogeneity levels, with 15 sources and 100 observations per source |
| [Table 2](tables/Main-Table-2/) | Mean test RMSE and Monte Carlo standard errors |
| [Table 3](tables/Main-Table-3/) | Full-sample weights of sources |
| [Table 4](tables/Main-Table-4/) | Full-sample coefficients and molecular-environment coverage |
| [Figure S1](figures/Supplement-Figure-S1/) | Sensitivity to the penalty on the weights of sources across all 24 simulation settings |

The following commands reproduce the figures and tables from saved results.

```sh
Rscript figures/Main-Figure-1/Main-Figure-1-from-rds.R
Rscript figures/Main-Figure-2/Main-Figure-2-from-rds.R
Rscript tables/Main-Table-1/Main-Table-1.R
Rscript tables/Main-Table-2/Main-Table-2-from-rds.R
Rscript tables/Main-Table-3/Main-Table-3-from-rds.R
Rscript tables/Main-Table-4/Main-Table-4-from-rds.R
Rscript figures/Supplement-Figure-S1/Supplement-Figure-S1.R
```

R figures use `ggplot2`, `patchwork`, `tikzDevice`, and TeX with `pdflatex`, TikZ, `standalone`, `mathpazo`, `newpx`, `newtxtext`, and `newtxmath`. The table scripts use base R. Figures 3 and 4 use the supplied kinase data. Figure 4 also requires the Python packages listed in its directory and `pdfcrop`.

```sh
Rscript figures/Main-Figure-3/Main-Figure-3.R
python3 -m pip install -r figures/Main-Figure-4/requirements.txt
python3 figures/Main-Figure-4/Main-Figure-4.py
```

## Refit the analyses

Install the dependencies and the local R package before repeating the analyses.

```sh
Rscript -e 'install.packages(c("glmnet", "nloptr", "ks", "ncvreg", "mvtnorm", "ggplot2", "patchwork", "tikzDevice"), repos = "https://cloud.r-project.org")'
R CMD INSTALL TransAW
```

### Simulation studies

[Figure 1](figures/Main-Figure-1/README.md) compares the methods over 200 Monte Carlo replications in each of 24 settings. We vary the number of sources (5, 10, 15, or 20), the sample size per source (100 or 300), and the heterogeneity level (`h = 2, 4, 6`). Relative efficiency is the mean squared coefficient error of target-only LASSO divided by that of the method under consideration. The saved results cover all settings and include Trans-AW without orthogonalization. The script for repeating the original comparison covers four methods at `h = 6`.

[Figure S1](figures/Supplement-Figure-S1/README.md) examines seven values of the penalty multiplier in all 24 settings. Within each replication, we keep the simulated data and cross-validation folds fixed as the multiplier varies. Halving or doubling the default value of 0.01 changed the mean squared coefficient error of Trans-AW by at most 6.8%.

### Kinase inhibition

The [kinase analysis](tables/Main-Table-2/README.md) uses 100 random 70:30 training–test splits. Compounds that share a molecular scaffold stay together in each split. The transfer methods use all nine historical assays in full. For internal cross-validation, each method assigns individual observations to folds. Trans-AW, Trans-LASSO, and target-only LASSO produced predictions for all 100 splits. RIW-TL produced predictions for 86 splits.

### Tuning

We use the one-standard-error rule for all regression penalties selected by cross-validation.

- [Trans-LASSO](https://doi.org/10.1111/rssb.12479) uses the authors’ implementation and regularization grid. A common penalty constant governs both the pooled regression and the sparse target adjustment.
- [RIW-TL](https://doi.org/10.1080/01621459.2026.2623997) uses LASSO for the preliminary source regressions and the smoothly clipped absolute deviation (SCAD) penalty for the preliminary target regression. It chooses the thresholds for filtering observations by minimizing cross-validation error and uses the authors’ formula for the final penalty.

The scripts download the authors’ code at fixed revisions and save it in `results/reference/`.

## Weights of sources

- **Trans-AW** averages the estimated weights across the two target folds.
- **Trans-LASSO** combines candidate estimators by Q-aggregation. In each internal split, we identify the candidate with the largest effective aggregation weight. We assign its selected sources weights proportional to their sample sizes. If the target-only candidate has the largest weight, every source receives zero. We average the two vectors without further normalization.
- **RIW-TL** sums the observation-level importance weights within each source and normalizes the totals across sources.

For Trans-LASSO, the effective aggregation weights are the coefficients in the convex combination that defines the final estimator. We track them through the successive updates because the last iteration alone can give different weights. The [kinase diagnostics](data/kinase-trans-lasso-diagnostics.rds) include the results for each candidate.

The [kinase data](data/kinase-panel.csv) contain one row per compound, with the 256 Morgan fingerprint bits followed by the inhibition measurements for p38α and the nine source kinases. The [data README](data/README.md) describes the columns, scaffold splits, and saved results.

## License

The package and analysis scripts use [GPL-3](LICENSE). The prepared ChEMBL data retain the license and attribution described in the data README.

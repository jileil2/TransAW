# Trans-AW

This repository contains the R package and reproducibility materials for *Adaptive Weighting of Sources in Transfer Learning for High-Dimensional Linear Regression*, by Jilei Lin, Huixia Judy Wang, Mingrui Liu, and Wenyi Wang.

Trans-AW estimates continuous weights for heterogeneous source datasets using target prediction loss. Bilevel estimation combines weighted lasso and post-lasso least squares with the minimization of penalized target prediction loss. Two-fold cross-fitting, an orthogonal correction based on Neyman orthogonality, and a sparse target adjustment account for estimation error in the weights and the remaining source–target coefficient difference. The target data determine how much information to borrow from each source.

## R package

```r
install.packages("remotes")
remotes::install_github("jileil2/TransAW", subdir = "TransAW")
library(TransAW)
```

By default, the source lasso penalty and target adjustment penalty are selected by cross-validation (CV) using the one-standard-error rule (`lambda.1se`). The source lasso penalty is reselected at each candidate vector of weights of sources, using fixed CV folds throughout the bilevel optimization. See the [package README](TransAW/README.md) for an example and [function documentation](TransAW/man/TransAW.Rd) for the arguments and fitted results.

## Reproduce the figures and tables

Run commands from the repository root. Scripts ending in `-from-rds.R` use saved results and do not refit the models. Generated files are written to `results/`; set `TRANSAW_WORKDIR` to choose another directory.

| Item | Contents |
| --- | --- |
| [Figure 1](figures/Main-Figure-1/) | Squared coefficient error and relative efficiency for the 24-setting simulation, including Trans-AW without orthogonalization |
| [Figure 2](figures/Main-Figure-2/) | Test RMSE across scaffold-based training–test splits |
| [Figure 3](figures/Main-Figure-3/) | Inhibition profiles for the target and source kinases |
| [Figure 4](figures/Main-Figure-4/) | Molecular environments for the three largest absolute Trans-AW coefficients |
| [Table 1](tables/Main-Table-1/) | Effective source sample sizes across three heterogeneity levels, with 15 sources and 100 observations per source |
| [Table 2](tables/Main-Table-2/) | Mean test RMSE and Monte Carlo standard errors |
| [Table 3](tables/Main-Table-3/) | Full-sample weights of sources |
| [Table 4](tables/Main-Table-4/) | Full-sample coefficients and molecular-environment coverage |
| [Supplementary Figure S1](figures/Supplement-Figure-S1/) | Penalty sensitivity with 100 observations per source; updated results pending |
| [Supplementary Figure S2](figures/Supplement-Figure-S2/) | Penalty sensitivity with 300 observations per source; updated results pending |

For example:

```sh
Rscript figures/Main-Figure-1/Main-Figure-1-from-rds.R
Rscript figures/Main-Figure-2/Main-Figure-2-from-rds.R
Rscript tables/Main-Table-1/Main-Table-1.R
Rscript tables/Main-Table-2/Main-Table-2-from-rds.R
Rscript tables/Main-Table-3/Main-Table-3-from-rds.R
Rscript tables/Main-Table-4/Main-Table-4-from-rds.R
```

R figures use `ggplot2`, `patchwork`, `tikzDevice`, and TeX with `pdflatex`, TikZ, `standalone`, `mathpazo`, `newpx`, `newtxtext`, and `newtxmath`. Table scripts use base R. Figure 3 is drawn directly from the supplied data. Figure 4 also requires the Python packages listed in its directory, `pdfcrop`, and `newtxtext`:

```sh
Rscript figures/Main-Figure-3/Main-Figure-3.R
python3 -m pip install -r figures/Main-Figure-4/requirements.txt
python3 figures/Main-Figure-4/Main-Figure-4.py
```

## Refit the analyses

Install the dependencies and local package first:

```sh
Rscript -e 'install.packages(c("glmnet", "nloptr", "ks", "ncvreg", "mvtnorm", "ggplot2", "patchwork", "tikzDevice"), repos = "https://cloud.r-project.org")'
R CMD INSTALL TransAW
```

The analysis scripts save individual fits and resume from those files. The [simulation instructions](figures/Main-Figure-1/README.md) and [kinase instructions](tables/Main-Table-2/README.md) describe full runs and smaller subsets.

In these analyses, all cross-validated regression regularization parameters use the one-standard-error rule. Trans-lasso uses the authors' implementation and regularization grid, with one-SE selection of the common penalty constant used in pooled estimation and sparse target adjustment ([Li et al., 2022](https://doi.org/10.1111/rssb.12479)). Residual importance weighted transfer learning (RIW-TL) uses one-SE selection for its preliminary source lasso and target smoothly clipped absolute deviation (SCAD) regressions; its observation-filtering thresholds still minimize CV error, and its final formula-based regularization parameter is unchanged ([Zhao et al., 2026](https://doi.org/10.1080/01621459.2026.2623997)). The authors' source files are downloaded at fixed revisions and cached in `results/reference/`.

Figure 1 includes 200 replications for each of 24 settings: `h = 2, 4, 6`, 5, 10, 15, or 20 sources, and 100 or 300 observations per source. The distances between source and target coefficient vectors are `0.1 * r_n`, `(h / 3) * sqrt(r_n)`, and `2 * h / 3` for compatible, mildly compatible, and non-compatible sources, respectively, where `r_n = sqrt(16 * log(500) / 150)`. The saved results include Trans-AW without orthogonalization, which estimates the weights and sparse target adjustment using the full target sample. Relative efficiency is target-only lasso's mean squared coefficient error divided by that of each method. The saved-result script reproduces the complete figure; the existing refitting entry point covers the four original methods at `h = 6`.

The kinase analysis uses 100 fixed 70:30 scaffold-based splits and the full historical source assays. Inner CV for regression tuning uses observation-level folds within each implementation. The saved results contain 100 successful predictions for Trans-AW, Trans-lasso, and target-only lasso, and 86 for RIW-TL. Failed RIW-TL predictions remain missing. The application optimizer continues infeasible solutions with tighter numerical tolerances while retaining the same data, folds, and objective.

The updated sensitivity analysis varies the penalty multiplier over seven values while holding the simulated data, target learning folds, and one-standard-error tuning rule fixed. Its code is included; the new results will be added when the run is complete.

## Weights of sources

Trans-AW averages the weights of sources across its two target folds. Trans-lasso combines candidate coefficient estimators by Q-aggregation. To summarize the weights of sources, we identify the candidate estimator with the largest effective aggregation weight in each internal sample split. Within that candidate, selected sources receive weights proportional to their sample sizes; the target-only candidate has an empty source subset and assigns zero weight to every source. The resulting two vectors are averaged without further normalization. This summary describes the dominant candidate in each split. For RIW-TL, the weights of sources are obtained by summing observation-level importance weights within each source and normalizing the totals.

Trans-lasso's effective aggregation weights are the coefficients in the convex combination of candidate estimators that defines its final coefficient estimate. They are tracked through the authors' smoothed coefficient updates and differ from the aggregation weights returned at the last iteration. Candidate-level kinase diagnostics are included in `data/kinase-trans-lasso-diagnostics.rds`.

The [data README](data/README.md) describes the public kinase data, fingerprints, and saved results.

## License

The package and analysis scripts use [GPL-3](LICENSE). The prepared ChEMBL data retain the license and attribution described in the data README.

# Trans-AW

This repository contains the R package and reproducibility materials for *Adaptive Weighting of Sources in Transfer Learning for High-Dimensional Linear Regression*, by Jilei Lin, Huixia Judy Wang, Mingrui Liu, and Wenyi Wang.

Trans-AW estimates continuous weights for heterogeneous source datasets using target prediction loss. It combines a source-weighted lasso and least-squares refit with a cross-fitted orthogonal correction and a sparse target adjustment. The target data determine how much information to borrow from each source.

## R package

```r
install.packages("remotes")
remotes::install_github("jileil2/TransAW", subdir = "TransAW")
library(TransAW)
```

Version 0.4.0 uses the one-standard-error rule (`lambda.1se`) for both the source lasso and the target adjustment. The source penalty is selected again at each candidate set of source weights, using the same CV folds throughout the weight search. See the [package README](TransAW/README.md) for an example and [function documentation](TransAW/man/TransAW.Rd) for the arguments and fitted results.

## Reproduce the figures and tables

Run commands from the repository root. Scripts ending in `-from-rds.R` use saved results and do not refit the models. Generated files are written to `results/`; set `TRANSAW_WORKDIR` to choose another directory.

| Item | Contents |
| --- | --- |
| [Figure 1](figures/Main-Figure-1/) | Coefficient error and relative efficiency for the completed eight-setting simulation |
| [Figure 2](figures/Main-Figure-2/) | Test RMSE across scaffold-based training–test splits |
| [Figure 3](figures/Main-Figure-3/) | Inhibition profiles for the target and source kinases |
| [Figure 4](figures/Main-Figure-4/) | Molecular environments for the three largest Trans-AW coefficients |
| [Table 1](tables/Main-Table-1/) | Effective source sample sizes by compatibility group |
| [Table 2](tables/Main-Table-2/) | Mean test RMSE and Monte Carlo standard errors |
| [Table 3](tables/Main-Table-3/) | Full-sample source weights |
| [Table 4](tables/Main-Table-4/) | Full-sample coefficients and molecular-environment frequencies |
| [Supplementary Figure S1](figures/Supplement-Figure-S1/) | Penalty sensitivity with 100 observations per source; updated results pending |
| [Supplementary Figure S2](figures/Supplement-Figure-S2/) | Penalty sensitivity with 300 observations per source; updated results pending |

For example:

```sh
Rscript figures/Main-Figure-1/Main-Figure-1-from-rds.R
Rscript figures/Main-Figure-2/Main-Figure-2-from-rds.R
Rscript tables/Main-Table-1/Main-Table-1-from-rds.R
Rscript tables/Main-Table-2/Main-Table-2-from-rds.R
Rscript tables/Main-Table-3/Main-Table-3-from-rds.R
Rscript tables/Main-Table-4/Main-Table-4-from-rds.R
```

R figures use `ggplot2`, `patchwork`, `tikzDevice`, and TeX with `pdflatex`, TikZ, `standalone`, `mathpazo`, and `newpx`. Table scripts use base R. Figure 3 is drawn directly from the supplied data. Figure 4 also requires the Python packages listed in its directory, `pdfcrop`, and `newtxtext`:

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

All methods use one-SE selection for cross-validated regression penalties. Trans-lasso uses the authors' implementation and lambda grid, with a one-SE common penalty constant that scales both pooling and target adjustment. RIW-TL uses one-SE selection for its preliminary source lasso and target SCAD fits; its threshold search still minimizes CV error, and its final formula-based penalty is unchanged. The authors' source files are downloaded at fixed revisions and cached in `results/reference/`.

The simulation uses `c1 = 0.1`, `c2 = 2`, and `c3 = 4`, with source distances `c1 * r_n`, `c2 * sqrt(r_n)`, and `c3`, respectively. It includes 200 replications for each combination of 5, 10, 15, or 20 sources and 100 or 300 observations per source. Figure 1 includes relative efficiency, defined as target-only lasso's mean coefficient error divided by each method's mean error. The first ten replications informed the choice of `c2`; the saved records also allow summaries of replications 11–200.

The kinase analysis uses 100 fixed 70:30 scaffold-based splits and the full historical source assays. Inner regression CV follows each implementation's ordinary folds. The saved results contain 100 successful predictions for Trans-AW, Trans-lasso, and target-only lasso, and 86 for RIW-TL. Failed RIW-TL predictions remain missing. The application optimizer continues infeasible solutions with tighter numerical tolerances while retaining the same data, folds, and objective.

The updated penalty-sensitivity analysis uses the same data, folds, and one-SE implementation over seven weight-penalty multipliers. Its code is included; the new results will be added when the run is complete.

## Source weights

Trans-AW averages its two fold-specific source-weight vectors. For Trans-lasso, the candidate with the largest effective aggregation weight is selected in each internal fit. Its sources receive weights proportional to their sample sizes; an empty candidate gives zero source weights. The two vectors are averaged without further normalization. RIW-TL sums observation-level importance weights within each source and normalizes the totals.

Trans-lasso's effective aggregation weights are tracked through the authors' smoothed coefficient updates. These are distinct from the last aggregation weights returned by the algorithm. Candidate-level kinase diagnostics are included in `data/kinase-trans-lasso-diagnostics.rds`.

The [data README](data/README.md) describes the public kinase data, fingerprints, and saved results.

## License

The package and analysis scripts use [GPL-3](LICENSE). The prepared ChEMBL data retain the license and attribution described in the data README.

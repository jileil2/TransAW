# Trans-AW

Trans-AW estimates a high-dimensional linear regression model for a target population using data from related populations. It learns how much to borrow from each source by minimizing penalized prediction loss in the target sample. A cross-fitted orthogonal correction reduces the effect of estimating the weights, and a sparse adjustment accounts for remaining differences between the target and the sources.

This repository accompanies *Adaptive Weighting of Sources in Transfer Learning for High-Dimensional Linear Regression* by Jilei Lin, Mingrui Liu, Wenyi Wang, and Huixia Judy Wang.

## Using the repository

- [TransAW](TransAW/) contains the R package, a worked example, and the function documentation.
- [Data](data/) contains the [kinase inhibition dataset](data/kinase-inhibition.csv). Each row gives the molecular fingerprint of one compound and its observed activity against ten kinases.
- [Figures](figures/) and [tables](tables/) follow the numbering in the paper. Each folder contains the corresponding analysis script, results, and instructions.

## R package

```r
install.packages("remotes")
remotes::install_github("jileil2/TransAW", subdir = "TransAW")
library(TransAW)
```

For both LASSO penalties, the package uses the one-standard-error rule. As the weights change, Trans-AW reselects the penalty for the source regression using the same cross-validation folds.

The [worked example](TransAW/README.md#example) illustrates how to estimate the target regression coefficients, inspect the weights of sources, and predict responses for new observations.

## Reproduce the figures and tables

Run the commands below from the repository root. They use the supplied data and saved estimates. The scripts write to `results/` by default. Set `TRANSAW_WORKDIR` to choose another directory.

| Simulation studies | Quantity of interest |
| --- | --- |
| [Figure 1](figures/Main-Figure-1/) | Mean squared coefficient error and relative efficiency across 24 settings |
| [Table 1](tables/Main-Table-1/) | Effective sample sizes for compatible, mildly compatible, and non-compatible sources |
| [Figure S1](figures/Supplement-Figure-S1/) | Sensitivity to the penalty on the weights of sources |

| Kinase inhibition | Analysis |
| --- | --- |
| [Figure 2](figures/Main-Figure-2/) | Five example compounds and the magnitudes of the ordinary least squares estimates for each kinase |
| [Figure 3](figures/Main-Figure-3/) and [Table 2](tables/Main-Table-2/) | Prediction error for p38α inhibition on compounds with previously unseen scaffolds |
| [Table 3](tables/Main-Table-3/) | Weights assigned to the nine source kinases |
| [Figure 4](figures/Main-Figure-4/) and [Table 4](tables/Main-Table-4/) | Molecular environments associated with the three largest absolute Trans-AW coefficients |

Rebuilding the tables from the saved results requires only base R. The figures use `ggplot2`, `patchwork`, `tikzDevice`, and a TeX installation with `pdflatex`, TikZ, `standalone`, `booktabs`, `mathpazo`, `newpx`, `newtxtext`, and `newtxmath`.

```sh
Rscript figures/Main-Figure-1/Main-Figure-1-from-rds.R
Rscript figures/Main-Figure-2/Main-Figure-2.R
Rscript figures/Main-Figure-3/Main-Figure-3-from-rds.R
Rscript figures/Supplement-Figure-S1/Supplement-Figure-S1.R
Rscript tables/Main-Table-1/Main-Table-1.R
Rscript tables/Main-Table-2/Main-Table-2-from-rds.R
Rscript tables/Main-Table-3/Main-Table-3-from-rds.R
Rscript tables/Main-Table-4/Main-Table-4-from-rds.R
```

To draw the molecular structures in Figure 4, install `pdfcrop` and the Python dependencies listed below.

```sh
python3 -m pip install -r figures/Main-Figure-4/requirements.txt
python3 figures/Main-Figure-4/Main-Figure-4.py
```

## Refit the analyses

To estimate the models from the data, install the local package and its dependencies.

```sh
Rscript -e 'install.packages(c("glmnet", "nloptr", "ks", "ncvreg", "mvtnorm", "ggplot2", "patchwork", "tikzDevice"), repos = "https://cloud.r-project.org")'
R CMD INSTALL TransAW
```

The [simulation guide](figures/Main-Figure-1/) describes the 24 settings and the four-method comparison available for `h = 6`. The [sensitivity analysis](figures/Supplement-Figure-S1/) covers all 24 settings. The [kinase analysis](tables/Main-Table-2/) explains how to repeat the prediction study, and [Table 3](tables/Main-Table-3/) describes how each method assigns weights to the source kinases.

We used the one-standard-error rule for regression penalties chosen by cross-validation. The analysis scripts download the implementations of [Trans-LASSO](https://doi.org/10.1111/rssb.12479) and [RIW-TL](https://doi.org/10.1080/01621459.2026.2623997) at the revisions used in the study.

## License

The R package and analysis scripts are distributed under [GPL-3](LICENSE). The [data guide](data/README.md#data-source-and-license) gives the citation and license for the ChEMBL data.

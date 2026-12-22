# Table 2. Prediction error for p38α inhibition

[Table 2](Main-Table-2.csv) reports mean test root mean squared error (RMSE) in percentage points of inhibition. [Figure 3](../../figures/Main-Figure-3/) shows the distribution of the same errors across training–test splits.

We averaged RMSE over the splits for which each method produced predictions (100 for Trans-AW, target-only LASSO, and Trans-LASSO, and 86 for RIW-TL). The Monte Carlo standard error in parentheses is the standard deviation of these errors divided by the square root of the number of completed splits.

To reproduce the table from the [saved predictions](../../data/intermediate/test-predictions.rds), run

```sh
Rscript tables/Main-Table-2/Main-Table-2-from-rds.R
```

## Repeat the prediction study

Each [training–test split](../../data/preparation/scaffold-splits.csv.gz) assigns compounds with the same generic Bemis–Murcko scaffold to the same set. We used 255 compounds to estimate the target regression and 109 to evaluate prediction. All nine source assays included all 364 compounds.

We used the one-standard-error rule for regression penalties selected by cross-validation. RIW-TL selected its observation-filtering thresholds by minimizing cross-validation error.

After [installing the dependencies](../../README.md#refit-the-analyses), run

```sh
Rscript tables/Main-Table-2/Main-Table-2.R
```

To examine the first split in R, use

```r
source("tables/Main-Table-2/fit-kinases.R")
predictions <- kinase_fits("predictions", splits = 1)
```

# Figure 3. Prediction of p38α inhibition

[Figure 3](Main-Figure-3.pdf) compares test root mean squared error (RMSE) across 100 random 70:30 training–test splits. In each split, compounds with the same molecular scaffold stayed together. The target training set comprised 255 compounds, leaving 109 for testing. All nine source assays retained the full library of 364 compounds.

The boxplots and [Table 2](../../tables/Main-Table-2/) use the same [test predictions](../../data/intermediate/test-predictions.rds). RMSE is expressed in percentage points of inhibition. RIW-TL produced predictions for 86 splits and the other methods for all 100.

To draw the boxplots from the saved predictions, run

```sh
Rscript figures/Main-Figure-3/Main-Figure-3-from-rds.R
```

To repeat the prediction study, follow the [setup instructions](../../README.md#refit-the-analyses) and run `Rscript figures/Main-Figure-3/Main-Figure-3.R`.

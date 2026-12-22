# Table 3. Weights of the nine source kinases

[Table 3](Main-Table-3.csv) summarizes how the three transfer learning methods used the nine kinase assays to predict p38α inhibition in the full sample of 364 compounds. We report the weights as percentages.

- **Trans-AW** averages the estimated weights over the two target folds.
- **Trans-LASSO** combines estimates from several candidate subsets. In each internal split, we identified the candidate with the largest effective aggregation weight and assigned its sources weights proportional to their sample sizes. We then averaged these weights across the two splits.
- **RIW-TL** assigns an importance weight to each observation. We summed these weights within each assay and divided each sum by the total across all nine assays.

For Trans-LASSO, the target-only candidate received the largest weight in both splits, so all nine entries in the table are zero. In the final coefficient estimate, the target-only candidate received 85.88% of the aggregation weight and candidates using source data received the remaining 14.12%.

To reproduce the table from the [saved weights](Main-Table-3.rds), run

```sh
Rscript tables/Main-Table-3/Main-Table-3-from-rds.R
```

Run `Rscript tables/Main-Table-3/aggregation-summary.R` to examine the individual Trans-LASSO candidates. To repeat the full-sample analysis, follow the [setup instructions](../../README.md#refit-the-analyses) and run `Rscript tables/Main-Table-3/Main-Table-3.R`.

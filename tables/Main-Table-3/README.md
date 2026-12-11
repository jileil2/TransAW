# Table 3. Full-sample source weights

The table summarizes the three transfer estimators fitted using all 364 target compounds and the nine source assays. Trans-AW weights are averaged over the two target folds. For Trans-lasso, the candidate with the largest effective aggregation weight is selected in each internal fit. Its sources receive weights proportional to sample size; the target-only candidate receives zeros. The two vectors are averaged without renormalization. These weights summarize the dominant candidates, not the final aggregated coefficient estimator. RIW-TL weights are normalized sums of observation weights within each source.

Run from the repository root:

```sh
Rscript tables/Main-Table-3/Main-Table-3-from-rds.R
```

To refit the models, run:

```sh
Rscript tables/Main-Table-3/Main-Table-3.R
```

The CSV and LaTeX table are written to `results/Main-Table-3/`. The refitted estimates are saved under `results/full-sample-one-se/` and reused by Table 4.

The saved one-SE full-sample fit has two dominant target-only candidates, so its nine source weights are zero. Its final coefficient estimator still has 14.12% effective aggregation weight on source-based candidates. Run `Rscript tables/Main-Table-3/aggregation-summary.R` for the separate full-sample coefficient-aggregation summary and all candidate-level weights. `data/kinase-trans-lasso-diagnostics.rds` retains the corresponding information for the full sample and all 100 prediction splits.

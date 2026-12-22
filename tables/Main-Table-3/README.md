# Table 3. Full-sample weights of sources

The table summarizes the three transfer estimators fitted using all 364 target compounds and the nine source assays. Trans-AW weights are averaged over the two target folds. Trans-lasso combines candidate coefficient estimators by Q-aggregation. For the summary of the weights of sources, we identify the candidate with the largest effective aggregation weight in each internal sample split. Its sources receive weights proportional to sample size; the target-only candidate assigns zero weight to every source. The two vectors are averaged without renormalization. These weights summarize the dominant candidates, not the final aggregated coefficient estimator. For RIW-TL, the weights of sources are normalized sums of observation-level importance weights within each source.

Run from the repository root:

```sh
Rscript tables/Main-Table-3/Main-Table-3-from-rds.R
```

To refit the models, run:

```sh
Rscript tables/Main-Table-3/Main-Table-3.R
```

The CSV and LaTeX table are written to `results/Main-Table-3/`. The refitted estimates are saved under `results/full-sample-one-se/` and reused by Table 4.

The saved one-SE full-sample fit has two dominant target-only candidates, so the weights of its nine sources are zero. The final coefficient estimate assigns 14.12% of its effective aggregation weight to candidate estimators that use source data. Run `Rscript tables/Main-Table-3/aggregation-summary.R` for the separate full-sample coefficient-aggregation summary and all candidate-level weights. `data/intermediate/trans-lasso-diagnostics.rds` retains the corresponding information for the full sample and all 100 prediction splits.

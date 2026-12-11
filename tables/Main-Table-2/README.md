# Table 2. Mean test error across scaffold splits

The saved table reports the mean and Monte Carlo standard error of test RMSE from the one-SE application analysis. Target-only lasso, Trans-lasso, and Trans-AW produced predictions for 100 splits, and RIW-TL for 86. All attempted splits are retained.

Run either command from the repository root. The first reads the manuscript data in `Main-Table-2.rds`. The second fits the models with the TransAW package.

```sh
Rscript tables/Main-Table-2/Main-Table-2-from-rds.R
Rscript tables/Main-Table-2/Main-Table-2.R
```

The CSV and LaTeX table and saved R data are included here. The scripts write new files to `results/Main-Table-2/` by default. See the [setup instructions](../../README.md#refit-the-analyses) before running a full analysis.

## Kinase analysis

The nine source assays measured the same compounds. Trans-AW uses their common design matrix to speed up estimation. Predictor scaling and target centering use only the target training set; each source response is centered separately. Models are estimated without an intercept on this centered scale, and predictions are transformed back to percentage points of inhibition. The source weights are optimized directly on the simplex.

Figure 2 and Table 2 share the same 100 scaffold splits. Tables 3 and 4 use the full sample. For example, run Table 2 from the measurements with the following command.

```sh
Rscript tables/Main-Table-2/Main-Table-2.R
```

To examine a single split in R, run the following commands.

```r
source("tables/Main-Table-2/fit-kinases.R")
predictions <- kinase_fits("predictions", splits = 1)
```

The Trans-LASSO refit calls the authors’ original implementation at a fixed revision. Eight-fold target cross-validation selects the penalty constant reused by the source candidates and target adjustments. Two fits hold out the first and last thirds for aggregation, and their coefficient estimates are averaged. RIW-TL returned predictions on 86 splits in the manuscript analysis. Each summary uses the completed splits for that method.

New fits are saved in `results/kinase-fits-one-se/`. Regression penalties use the one-standard-error rule. RIW-TL retains its minimum-error threshold search and formula-based final penalty. If the Trans-AW optimizer returns weights outside the simplex tolerance, the application wrapper continues from that solution with tighter numerical tolerances, keeping the same data, folds, and objective.

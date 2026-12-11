# Table 2. Mean test RMSE across training–test splits

The saved table reports mean test root mean squared error (RMSE) and its Monte Carlo standard error across random training–test splits. The standard error is the split-level standard deviation divided by the square root of the number of completed splits, conditional on the observed dataset. Target-only lasso, Trans-lasso, and Trans-AW produced predictions for 100 splits, and RIW-TL for 86. All attempted splits are retained.

Run either command from the repository root. The first reads the manuscript data in `Main-Table-2.rds`. The second refits Trans-AW with the package and the benchmark methods with their respective implementations.

```sh
Rscript tables/Main-Table-2/Main-Table-2-from-rds.R
Rscript tables/Main-Table-2/Main-Table-2.R
```

The CSV and LaTeX table and saved R data are included here. The scripts write new files to `results/Main-Table-2/` by default. See the [setup instructions](../../README.md#refit-the-analyses) before running a full analysis.

## Kinase analysis

The nine source assays measured the same compounds. Trans-AW uses their common design matrix to speed up estimation. Predictor scaling and target centering use only the target training set; each source response is centered separately. Trans-AW is estimated without an intercept on this centered scale. The benchmark methods retain their implementations' regression settings. Predictions are transformed back to percentage points of inhibition. The weights of sources are optimized directly on the simplex.

Figure 2 and Table 2 share the same 100 scaffold-based training–test splits. Tables 3 and 4 use the full sample. For example, run Table 2 from the measurements with the following command.

```sh
Rscript tables/Main-Table-2/Main-Table-2.R
```

To examine a single split in R, run the following commands.

```r
source("tables/Main-Table-2/fit-kinases.R")
predictions <- kinase_fits("predictions", splits = 1)
```

The Trans-lasso refit uses the authors’ implementation at a fixed revision, with the one-standard-error tuning choice used in this study. Eight-fold target CV selects the common penalty constant reused for pooled estimation and sparse target adjustment in the candidate estimators. Two internal sample splits hold out the first and last thirds for Q-aggregation, and the resulting coefficient estimates are averaged. RIW-TL returned predictions on 86 splits in the manuscript analysis. Each summary uses the completed splits for that method.

New fits are saved in `results/kinase-fits-one-se/`. Cross-validated regression regularization parameters use the one-standard-error rule. RIW-TL retains its minimum-CV-error search for observation-filtering thresholds and its formula-based final regularization parameter. If the Trans-AW optimizer returns weights outside the simplex tolerance, the application wrapper continues from that solution with tighter numerical tolerances, keeping the same data, folds, and objective.

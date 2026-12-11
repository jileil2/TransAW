# Supplementary Figure S2

Sensitivity to the penalty on the weights of sources, with 300 observations per source. The updated study uses the same `c2 = 2` design and one-standard-error selection of regression regularization parameters as Figure 1. It varies the penalty multiplier over `0, 0.0025, 0.005, 0.01, 0.02, 0.05, 0.1`, with 200 replications for each of 5, 10, 15, and 20 source datasets.

The updated results are still being computed. Saved figures from the earlier design are not included as current results.

To run the analysis from the repository root:

```sh
Rscript figures/Supplement-Figure-S2/Supplement-Figure-S2.R
```

Each fit uses the same simulated data and target learning folds as the corresponding fit in the main simulation study. The shared cache reuses target-only lasso and the default `0.01` Trans-AW fit when available. The plot shows mean squared coefficient error with pointwise 95% Monte Carlo intervals, using error bars for Trans-AW and a shaded band for target-only lasso.

After the current saved results are available, `Supplement-Figure-S2-from-rds.R` will redraw the figure without refitting.

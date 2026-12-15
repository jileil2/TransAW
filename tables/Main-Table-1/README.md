# Table 1

Mean effective source sample sizes for compatible, mildly compatible, and non-compatible sources across three heterogeneity levels (`h = 2, 4, 6`), with `m = 15` sources and `n_k = 100` observations per source. Each setting has 200 Monte Carlo replications. Parentheses give Monte Carlo standard errors.

From the repository root, run:

```sh
Rscript tables/Main-Table-1/Main-Table-1.R
```

This command uses base R to regenerate the CSV and LaTeX table from the saved results. Outputs are written to `results/Main-Table-1/`; set `TRANSAW_WORKDIR` to use another output directory. The earlier command, `Main-Table-1-from-rds.R`, calls the same script.

## Saved results

`Main-Table-1.rds` contains 5,400 replication-level records: three heterogeneity levels, three methods, three compatibility groups, and 200 replications. The columns are:

| Column | Meaning |
| --- | --- |
| `h` | Heterogeneity level |
| `n` | Sample size of each source, fixed at 100 |
| `m` | Number of sources, fixed at 15 |
| `rep` | Monte Carlo replication |
| `method` | Trans-AW, Trans-lasso, or RIW-TL |
| `group` | Compatible, mildly compatible, or non-compatible sources |
| `weight` | Sum of the weights within the compatibility group |
| `effective_n` | Group-specific effective source sample size |

These records come from the complete simulation results underlying Figure 1. They contain the group summaries for each replication, rather than individual regression coefficients or individual weights of sources.

For group `g`, the effective source sample size is

```text
N_eff,g = w_g / sum_{k in g} [(w_k / w_g)^2 / n_k],
```

where `w_g` is the sum of the weights within the group. The value is zero when `w_g = 0`. Trans-AW uses weights averaged over its two target folds. Trans-lasso uses the sample-size-proportional weights of sources in the dominant candidate, averaged across its two internal splits. RIW-TL uses normalized sums of observation-level importance weights within each source.

`borrowing-table.R` computes the mean of `effective_n` and its Monte Carlo standard error, `sd(effective_n) / sqrt(200)`, for each table cell. The LaTeX output matches the manuscript's caption, method labels, row order, and table note. The script does not rerun the simulations.

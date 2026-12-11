# Table 1

Effective source sample sizes for the compatible, mildly compatible, and non-compatible groups, summarized over 200 replications. The table covers both source sample sizes and is organized by the number of sources. Parentheses report Monte Carlo standard errors.

```sh
Rscript tables/Main-Table-1/Main-Table-1-from-rds.R
```

The saved source weights use the completed `c2 = 2` simulation and the dominant-candidate definition for Trans-lasso described in the root README. Trans-AW weights are averaged over its two target folds. The table's calculation uses the resulting source-weight vector for each replication.

To refit the simulations:

```sh
Rscript tables/Main-Table-1/Main-Table-1.R
```

Figure 1 and Table 1 share the per-method cache in `results/simulation-one-se/`.

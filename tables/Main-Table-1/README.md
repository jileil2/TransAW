# Table 1

Effective source sample sizes for the compatible, mildly compatible, and non-compatible groups, summarized over 200 Monte Carlo replications. The table covers both source sample sizes and is organized by the number of sources. Parentheses report Monte Carlo standard errors.

```sh
Rscript tables/Main-Table-1/Main-Table-1-from-rds.R
```

The saved weights of sources use the completed `c2 = 2` simulation and the dominant-candidate definition for Trans-lasso described in the root README. Trans-AW weights are averaged over its two target folds. The table's calculation uses the resulting vector of weights of sources for each replication. For group `g`, the reported quantity is its total weight `w_g` multiplied by the within-group effective sample size:

```text
N_eff,g = w_g / sum_{k in g} [(w_k / w_g)^2 / n_k].
```

It is zero when `w_g = 0`. Thus the reported measure accounts for both the distribution of weights within a group and the total weight assigned to that group.

To refit the simulations:

```sh
Rscript tables/Main-Table-1/Main-Table-1.R
```

Figure 1 and Table 1 share the per-method cache in `results/simulation-one-se/`.

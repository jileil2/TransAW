# Table 1. Effective sample sizes by source compatibility

[Table 1](Main-Table-1.csv) compares how much information each method borrows from compatible, mildly compatible, and non-compatible sources as source–target heterogeneity increases. We considered 15 sources with 100 observations each at three heterogeneity levels (2, 4, and 6). Entries are means over 200 replications, with Monte Carlo standard errors in parentheses.

The effective sample size of a group reflects both its total weight and how that weight is distributed among its sources. For a group with total weight $w_g>0$, it equals

$$N_g^{\mathrm{eff}} = w_g \left\{\sum_{k\in g}\frac{(w_k/w_g)^2}{n_k}\right\}^{-1},$$

where $w_k$ and $n_k$ are the weight and sample size of source $k$. A group with zero weight has effective sample size zero. [Table 3](../Main-Table-3/) describes how we calculated the weights for each method.

To reproduce the CSV and LaTeX table from the [saved simulation results](Main-Table-1.rds), run

```sh
Rscript tables/Main-Table-1/Main-Table-1.R
```

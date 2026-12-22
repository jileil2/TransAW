# Figure 2. Molecular fingerprints and kinase inhibition

[Panel (a)](Main-Figure-2.pdf) shows how the chemical structure of a compound enters the regression. The [snapshot](snapshot.csv) pairs the first and last 12 Morgan fingerprint bits with observed p38α inhibition at 1 μM. We chose five compounds to illustrate variation across these bits.

For panel (b), we regressed percent inhibition on the fingerprint bits separately for each kinase by ordinary least squares. Bits 82 and 101 were constant across all 364 compounds. Across the ten assays, 759 of the 2,540 estimated coefficients were smaller than 2 percentage points in absolute value. The heatmap shows their magnitudes. The [coefficient table](ols-coefficients.csv) retains their signs.

Run the following command from the repository root to reproduce both panels from the [kinase data](../../data/kinase-inhibition.csv).

```sh
Rscript figures/Main-Figure-2/Main-Figure-2.R
```

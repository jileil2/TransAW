# Table 4. Morgan fingerprint bits associated with p38α inhibition

Among the 75 bits selected by Trans-AW in the full sample, bits 204, 242, and 215 had the largest absolute coefficients. [Table 4](Main-Table-4.csv) reports the estimates in percentage points of inhibition alongside the molecular environments shown in [Figure 4](../../figures/Main-Figure-4/).

Frequency is the proportion of compounds carrying a given bit that contain the highlighted environment. For example, 34 compounds carried bit 204, and 26 of them contained the substituted imidazole junction shown in Figure 4a.

To reproduce the table from the [full-sample estimates](../../data/intermediate/full-sample-estimates.rds) and [molecular examples](../../data/intermediate/fingerprint-examples.csv), run

```sh
Rscript tables/Main-Table-4/Main-Table-4-from-rds.R
```

To repeat the full-sample analysis, follow the [setup instructions](../../README.md#refit-the-analyses) and run `Rscript tables/Main-Table-4/Main-Table-4.R`. This script shares the estimates used for [Table 3](../Main-Table-3/).

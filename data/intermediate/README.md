# Saved results for the kinase analysis

These files let readers reproduce the prediction errors, weights of sources, and molecular examples without repeating the model estimation. The [compound data](../kinase-inhibition.csv) are available separately.

| Analysis | Saved results |
| --- | --- |
| [Figure 3](../../figures/Main-Figure-3/) and [Table 2](../../tables/Main-Table-2/) | [Test predictions](test-predictions.rds) for each compound and method, indexed by split |
| [Table 3](../../tables/Main-Table-3/) | [Trans-LASSO candidate subsets and aggregation weights](trans-lasso-diagnostics.rds) for the full sample and each training–test split |
| [Table 4](../../tables/Main-Table-4/) | [Full-sample estimates](full-sample-estimates.rds), including the regression coefficients for each fingerprint bit |
| [Figure 4](../../figures/Main-Figure-4/) and [Table 4](../../tables/Main-Table-4/) | [Molecular environments](fingerprint-examples.csv) and their frequencies among compounds carrying each bit |

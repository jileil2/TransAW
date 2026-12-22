# Table 4. Fingerprint coefficients and environment coverage

The table reports the three largest absolute Trans-AW coefficients from the saved one-SE full-sample analysis: bit 204 (14.39), bit 242 (9.08), and bit 215 (8.35). Coverage is the number of bit-positive compounds containing the highlighted molecular environment divided by the number of bit-positive compounds.

Run from the repository root:

```sh
Rscript tables/Main-Table-4/Main-Table-4-from-rds.R
```

This uses `data/intermediate/full-sample-estimates.rds` and `data/intermediate/fingerprint-examples.csv`. To use a fresh full-sample fit, run `Rscript tables/Main-Table-4/Main-Table-4.R`. The CSV and LaTeX output are written to `results/Main-Table-4/`.

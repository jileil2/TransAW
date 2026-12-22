# Kinase inhibition data

**Start with [kinase-inhibition.csv](kinase-inhibition.csv).** Each row represents one of 364 compounds in the GSK Published Kinase Inhibitor Set. The 256 Morgan fingerprint bits are followed by measurements of percent inhibition at 1 μM for p38α and nine source kinases.

## Analysis table

| Columns | Description |
| --- | --- |
| `compound` | ChEMBL identifier of the parent compound. |
| `bit0`–`bit255` | The 256 binary features of the radius-two Morgan fingerprint. A value of 1 indicates that at least one molecular environment maps to that bit. |
| `P38alpha` | Percent inhibition of the target kinase p38α at 1 μM. |
| `P38beta`, `MAPKAPK3`, `P38gamma`, `P38delta`, `FYN`, `YES`, `LCK`, `Aurora-A`, `AKT1` | Percent inhibition of the nine source kinases at 1 μM. `MAPKAPK3` denotes MK3. |
| `scaffold` | Generic Bemis–Murcko scaffold identifier used to group compounds for training and testing. |

To read the fingerprints and the target response in R, run the following from the repository root.

```r
panel <- read.csv("data/kinase-inhibition.csv", check.names = FALSE)
x <- as.matrix(panel[paste0("bit", 0:255)])
rownames(x) <- panel$compound
y <- panel$P38alpha
```

## Raw data and preparation

The [original PKIS screening records](https://github.com/SpencerEricksen/informers/blob/5fd3934f5789c371026fc9eece1846ff1294122b/data/original_data/pkis1/PKIS_screening_data.csv.gz) are available from the archive maintained by Spencer Ericksen and colleagues. The [preparation script](preparation/prepare-kinase-data.py) averages repeated measurements for each compound and kinase, then calculates Morgan fingerprints and generic Bemis–Murcko scaffolds.

To rebuild the table, download the archived file and run the following command from the repository root. We used Python 3.11 and RDKit 2024.09.6.

```sh
python3 data/preparation/prepare-kinase-data.py PKIS_screening_data.csv.gz
```

The [preparation folder](preparation/) also contains the [compound structures](preparation/compound-smiles.csv) in SMILES notation and the [training and test assignments](preparation/scaffold-splits.csv.gz) for all 100 scaffold splits. Each split holds out 109 compounds from the target assay and retains all nine source assays.

## Intermediate results

The [intermediate folder](intermediate/) contains the saved results used to reproduce the kinase analysis.

| File | Contents |
| --- | --- |
| [test-predictions.rds](intermediate/test-predictions.rds) | Predictions for each test compound across the 100 splits. RIW-TL returned predictions for 86 splits. |
| [full-sample-estimates.rds](intermediate/full-sample-estimates.rds) | Regression coefficients, intercepts and weights of sources estimated using all 364 compounds. |
| [trans-lasso-diagnostics.rds](intermediate/trans-lasso-diagnostics.rds) | Candidate subsets and aggregation weights for Trans-LASSO in the full sample and each split. |
| [fingerprint-examples.csv](intermediate/fingerprint-examples.csv) | Molecular environments, example compounds and coverage counts for bits 204, 242 and 215. |

## Data source and license

Hersey, A. (2012). *Compounds: GSK PKIS; Assays: Nanosyn kinase panel*. ChEMBL, EMBL-EBI. Accession CHEMBL1961873. [Dataset DOI](https://doi.org/10.6019/CHEMBL1961873) · [ChEMBL record](https://www.ebi.ac.uk/chembl/explore/document/CHEMBL1961873)

[Elkins et al. (2016)](https://doi.org/10.1038/nbt.3374) describe the compound library and the kinase assays.

The prepared measurements and derived compound features are distributed under the ChEMBL data license, Creative Commons Attribution–ShareAlike 3.0 Unported. [ChEMBL licensing](https://chembl.gitbook.io/chembl-interface-documentation/about#data-licensing) · [License terms](https://creativecommons.org/licenses/by-sa/3.0/)

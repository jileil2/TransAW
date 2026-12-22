# Kinase inhibition data

**[kinase-inhibition.csv](kinase-inhibition.csv)** is the dataset used in Section 5. Each row represents one of 364 compounds in the GSK Published Kinase Inhibitor Set. The aim is to predict p38α inhibition from molecular structure, using measurements from nine other kinases to improve prediction.

The [preparation](preparation/) folder contains the script that builds the dataset, the chemical structures, and the assignments to training and test sets. The [intermediate](intermediate/) folder contains predictions, estimates, and molecular annotations used to reproduce the figures and tables.

## Analysis table

| Columns | Description |
| --- | --- |
| `compound` | ChEMBL identifier of the parent compound. |
| `bit1`–`bit256` | A radius-two Morgan fingerprint. Columns 1 through 256 correspond to RDKit indices 0 through 255. A bit equals 1 if at least one local molecular environment maps to it and 0 otherwise. |
| `P38alpha` | Percent inhibition of the target kinase p38α at 1 μM. |
| `P38beta`, `MAPKAPK3`, `P38gamma`, `P38delta`, `FYN`, `YES`, `LCK`, `Aurora-A`, `AKT1` | Percent inhibition of the nine source kinases at 1 μM. `MAPKAPK3` denotes MK3. |
| `scaffold` | Generic Bemis–Murcko scaffold identifier used to group compounds for training and testing. |

The following example reads the fingerprint matrix and the target response from the repository root.

```r
panel <- read.csv("data/kinase-inhibition.csv", check.names = FALSE)
x <- as.matrix(panel[paste0("bit", 1:256)])
rownames(x) <- panel$compound
y <- panel$P38alpha
```

## Original screening records

The [original PKIS screening records](https://github.com/SpencerEricksen/informers/blob/5fd3934f5789c371026fc9eece1846ff1294122b/data/original_data/pkis1/PKIS_screening_data.csv.gz) are available from the archive maintained by Spencer Ericksen and colleagues. The [preparation script](preparation/prepare-kinase-data.py) averages repeated measurements for each compound and kinase, then calculates Morgan fingerprints and generic Bemis–Murcko scaffolds.

To rebuild the table, download the archived file and run the following command from the repository root. We used Python 3.11 and RDKit 2024.09.6.

```sh
python3 data/preparation/prepare-kinase-data.py PKIS_screening_data.csv.gz
```

The script also saves the [compound structures](preparation/compound-smiles.csv) in SMILES notation. The [100 training–test splits](preparation/scaffold-splits.csv.gz) are supplied separately. In each split, 255 compounds form the target training set and 109 form the test set. Compounds with the same scaffold stay together. All nine source assays retain all 364 compounds.

## Intermediate results

| File | Contents |
| --- | --- |
| [test-predictions.rds](intermediate/test-predictions.rds) | Predictions for each test compound, used to calculate the errors in Figure 3 and Table 2. |
| [full-sample-estimates.rds](intermediate/full-sample-estimates.rds) | Regression coefficients, intercepts, and weights of sources from the analysis of all 364 compounds. |
| [trans-lasso-diagnostics.rds](intermediate/trans-lasso-diagnostics.rds) | Candidate subsets and aggregation weights for Trans-LASSO in the full sample and each split. |
| [fingerprint-examples.csv](intermediate/fingerprint-examples.csv) | Example compounds, molecular environments, and frequency counts for the three bits in Figure 4 and Table 4. |

## Data source and license

Hersey, A. (2012). *Compounds: GSK PKIS; Assays: Nanosyn kinase panel*. ChEMBL, EMBL-EBI. Accession CHEMBL1961873. [Dataset DOI](https://doi.org/10.6019/CHEMBL1961873) · [ChEMBL record](https://www.ebi.ac.uk/chembl/explore/document/CHEMBL1961873)

[Elkins et al. (2016)](https://doi.org/10.1038/nbt.3374) describe the compound library and the kinase assays.

The prepared measurements and derived compound features are distributed under the ChEMBL data license, Creative Commons Attribution–ShareAlike 3.0 Unported. [ChEMBL licensing](https://chembl.gitbook.io/chembl-interface-documentation/about#data-licensing) · [License terms](https://creativecommons.org/licenses/by-sa/3.0/)

# Preparing the kinase data

To analyze the compounds, open [kinase-inhibition.csv](../kinase-inhibition.csv). The files here describe how the data were prepared and how compounds were assigned to the training and test sets.

- [prepare-kinase-data.py](prepare-kinase-data.py) averages repeated measurements for each compound and kinase and derives molecular fingerprints and scaffolds from the [original screening records](../README.md#original-screening-records).
- [compound-smiles.csv](compound-smiles.csv) records the molecular structure of each compound in SMILES notation. [Figure 4](../../figures/Main-Figure-4/) uses these structures to identify and draw the highlighted molecular environments.
- [scaffold-splits.csv.gz](scaffold-splits.csv.gz) records the training and test assignments used in [Figure 3](../../figures/Main-Figure-3/) and [Table 2](../../tables/Main-Table-2/). Each split keeps compounds with a common scaffold together.

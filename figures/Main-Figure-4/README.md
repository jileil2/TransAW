# Figure 4. Representative molecular environments

The panels show representative environments for bits 204, 242, and 215, the three bits with the largest absolute Trans-AW coefficients in the saved one-SE full-sample analysis. The examples are the substituted imidazole junction in SB-221466, the trifluoromethylphenyl environment in SB-253226, and the aryl--heteroaryl junction in SB-239272. Their highlighted environments occur in 26/34, 21/27, and 53/66 bit-positive compounds, respectively.

Run from the repository root:

```sh
python3 -m pip install -r figures/Main-Figure-4/requirements.txt
python3 figures/Main-Figure-4/Main-Figure-4.py
```

The script rebuilds the 256-bit radius-two Morgan fingerprints from the compound SMILES, calculates environment coverage, and draws the stored atom and bond highlights. It writes vector drawings and the assembled figure to `results/Main-Figure-4/`. A TeX installation with `pdflatex`, `pdfcrop`, `standalone`, and `newtxtext` is required.

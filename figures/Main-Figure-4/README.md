# Figure 4. Molecular environments associated with p38α inhibition

[Figure 4](Main-Figure-4.pdf) shows examples of the three Morgan fingerprint bits with the largest absolute Trans-AW coefficients. The highlighted regions mark a substituted imidazole junction in SB-221466 (bit 205), a trifluoromethylphenyl motif in SB-253226 (bit 243), and an aryl–heteroaryl junction in SB-239272 (bit 216).

A bit can encode several molecular environments. [Table 4](../../tables/Main-Table-4/) reports how often the highlighted environment occurs among compounds carrying each bit.

To assemble the figure from the supplied drawings, compile [Main-Figure-4.tex](Main-Figure-4.tex) with `pdflatex` in this folder. To redraw the structures from the [compound records](../../data/preparation/compound-smiles.csv) and verify the frequencies, run the following commands from the repository root.

```sh
python3 -m pip install -r figures/Main-Figure-4/requirements.txt
python3 figures/Main-Figure-4/Main-Figure-4.py
```

The drawing script also requires `pdfcrop` and a TeX installation with `pdflatex`, `standalone`, and `newtxtext`.

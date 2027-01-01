# Bibliography examples

These Typst documents demonstrate author–date citations, narrative citations,
reference lists, and link integration. The `.bib` files are kept beside the
examples so each document can be compiled independently.

Compile an example manually from the repository root, for example:

```bash
typst compile --root . tests/examples/bibliography/reference_rules.typ .build/reference_rules.pdf
```

The bibliography-model example uses synthetic BibLaTeX records that illustrate
the current Quati CSL branches. It is not a transcription of the examples
printed in ABNT NBR 6023:2025.

To inspect the same BibLaTeX entries rendered directly by Hayagriva with
Quati's CSL, run:

```bash
python3 scripts/haya.py csl tests/examples/bibliography/reference_rules.bib
```

The command writes `hayagriva-project-csl.json`,
`hayagriva-project-csl.txt`, and `hayagriva-project-csl.html` under
`.build/haya/reference_rules/`. The same command can render the conversion
example independently:

```bash
python3 scripts/haya.py csl tests/examples/bibliography/hayagriva_mapping.bib
```

Its artifacts are written under `.build/haya/hayagriva_mapping/`. These files
expose the CSL content and formatting produced from the selected BibLaTeX
input; the Typst examples are compiled separately and manually.

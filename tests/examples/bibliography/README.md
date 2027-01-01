# Bibliography examples

These Typst documents demonstrate author–date citations, narrative citations,
reference lists, and link integration. The `.bib` files are kept beside the
examples so each document can be compiled independently.

`reference_rules.bib` and `reference_rules.typ` cover the numbered examples
from the first implementation tranche of ABNT NBR 6023:2025:

- 7.1.1 and 7.1.2;
- 7.2.1 and 7.2.2;
- 7.3 and 7.4;
- 7.7.5 and 7.7.6;
- 7.20.

The fixture has 43 records: one record for each example case, including separate records
where the standard presents essential and complementary-element versions.
The record keys identify the subsection and example number. Metadata values
are structurally adapted for the fixture rather than transcribed verbatim from
the copyrighted standard; the document types, field roles, and essential /
complementary distinctions follow the numbered examples. The fixture is for
manual visual inspection, not an automated test suite.

Compile manually from the repository root:

```bash
typst compile --root . tests/examples/bibliography/reference_rules.typ .build/reference_rules.pdf
```

To inspect the same BibLaTeX records rendered directly by Hayagriva with
Quati's CSL, run:

```bash
python3 scripts/haya.py csl tests/examples/bibliography/reference_rules.bib
```

The command writes `hayagriva-project-csl.json`,
`hayagriva-project-csl.txt`, and `hayagriva-project-csl.html` under
`.build/haya/reference_rules/`. The `hayagriva_mapping.bib` file remains a
separate diagnostic example for inspecting BibLaTeX-to-Hayagriva conversion;
render it with:

```bash
python3 scripts/haya.py csl tests/examples/bibliography/hayagriva_mapping.bib
```

Its artifacts are written under `.build/haya/hayagriva_mapping/`. Typst
examples are compiled separately and manually.

# Maintenance scripts

## Active CSL generation

`gen_prose_csl.py` generates `src/bibliography/bibliography_style_prose.csl`
from the canonical `src/bibliography/bibliography_style.csl`. It is covered by
`tests/test_gen_prose_csl.py` and is run by `scripts/test.py` before the Typst
artifact stage.

```bash
python3 scripts/gen_prose_csl.py          # regenerate
python3 scripts/gen_prose_csl.py --check  # validate the committed output
python3 scripts/gen_prose_csl.py --watch  # watch the canonical CSL
```

## Hayagriva investigation helpers

`haya_inspect.sh`, `haya_audit.sh`, and `haya_render.sh` are retained as
exploratory tools from the initial BibLaTeX → Hayagriva → CSL investigation.
They are not required by the project test suite and are not compliance tests.
Their static BibLaTeX heuristics are incomplete; do not use them as evidence
that a reference is valid or that Hayagriva preserves every source field.

The planned reference-corpus work should replace these helpers with a single
version-aware pipeline that can, for each fixture entry, capture: (1) original
BibLaTeX data, (2) Hayagriva's parsed representation, and (3) rendered output
under the canonical and prose CSL files. That pipeline should produce inspectable
text/JSON artifacts without compiling the complete Typst templates.

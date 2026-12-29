# Maintenance scripts

The maintenance commands are documented centrally in
[Development and validation](../docs/development.md):

- `python3 scripts/test.py` runs the full test and artifact suite.
- `python3 scripts/test.py --python-only` runs Python checks without Typst.
- `python3 scripts/check_dependencies.py` audits package pins and font metadata.
- `python3 scripts/gen_prose_csl.py` regenerates the narrative-citation CSL.
- `python3 scripts/haya.py` inspects, audits, and renders Hayagriva data.

The generated `src/bibliography/bibliography_style_prose.csl` is derived from
the canonical `bibliography_style.csl`; do not edit the generated file by hand.

# Maintenance scripts

The bibliography acceptance command compiles the BibLaTeX example through
Quati's actual Typst/CSL pipeline and creates one PDF for comparison with the
corresponding NBR 6023:2025 examples:

```bash
python3 scripts/test.py --only bibliography
```

The output is `.build/smoke/reference_rules.pdf`. This is an end-to-end
compilation, not a unit or regression test. The broader package smoke build is
available with `python3 scripts/test.py`.

`haya.py` provides optional diagnostics (`csl`, `audit`, `inspect`, and
`pipeline`) for investigating BibLaTeX → Hayagriva → CSL conversion. These
commands are not required for the bibliography acceptance workflow.

The generated `src/bibliography/bibliography_style_prose.csl` is derived from
the canonical `bibliography_style.csl`; do not edit the generated file by hand.

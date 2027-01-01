# Maintenance scripts

## Direct bibliography rendering

`scripts/haya.py` renders a BibLaTeX file with the canonical Quati CSL through
the pinned Hayagriva Rust API:

```bash
python3 scripts/haya.py csl tests/examples/bibliography/reference_rules.bib
```

By default, the output is written to
`.build/haya/<bibliography-name>/`. The command generates exactly these
renderings:

- `hayagriva-project-csl.json`: structured output, including plain and HTML
  rendering for every bibliography entry and CSL layout metadata.
- `hayagriva-project-csl.txt`: readable plain-text rendering in CSL order,
  preserving each BibLaTeX key.
- `hayagriva-project-csl.html`: browser-readable rendering with safe formatting
  markup and absolute HTTP(S) links.

The renderer requires Cargo and Rust 1.85 or newer. Hayagriva is pinned to
`0.10.1` by `scripts/haya-csl-runner/Cargo.toml`.

## CSL prose variant

`src/bibliography/bibliography_style_prose.csl` is generated from the canonical
`bibliography_style.csl`. Regenerate it after editing the canonical style:

```bash
python3 scripts/gen_prose_csl.py
```

Do not edit the generated prose style by hand.

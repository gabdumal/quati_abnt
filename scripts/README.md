# Maintenance scripts

The maintenance commands are documented centrally in
[Development and validation](../docs/development.md):

- `python3 scripts/test.py` smoke-compiles the two templates and two representative bibliography examples, and checks the generated CSL file. Inspect layout and spacing manually.
- `python3 scripts/check_dependencies.py` audits package pins and font metadata.
- `python3 scripts/gen_prose_csl.py` regenerates the narrative-citation CSL.
- `python3 scripts/haya.py csl tests/fixtures/bibliography/hayagriva_mapping.bib` renders only the project CSL through the pinned Hayagriva Rust API, without Typst/PDF.
- `python3 scripts/haya.py pipeline tests/fixtures/bibliography/hayagriva_mapping.bib` records the BibLaTeX inventory, Hayagriva YAML conversion, built-in APA sanity rendering, direct custom-CSL output via the pinned Rust API, and the Typst integration preview.
- `python3 -m unittest discover -s scripts -p 'test_haya.py' -v` tests the Python diagnostic orchestration and output contract.
- `cargo test --manifest-path scripts/haya-csl-runner/Cargo.toml` tests the direct Hayagriva CSL renderer.
- `cargo fmt --manifest-path scripts/haya-csl-runner/Cargo.toml -- --check` checks Rust formatting.

The generated `src/bibliography/bibliography_style_prose.csl` is derived from
the canonical `bibliography_style.csl`; do not edit the generated file by hand.

The pipeline is documented in [`../docs/bibliography.md`](../docs/bibliography.md),
which also records the NBR 6023:2025 traceability matrix and the current
BibLaTeX → Hayagriva → CSL limitations.

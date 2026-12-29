# Maintenance scripts

## Validation

Run the complete artifact suite from the repository root:

```bash
python3 scripts/test.py
```

This runs the Python tooling tests, verifies the generated prose CSL, compiles
registered Typst fixtures and both templates, inspects their PDFs, and checks
expected compiler failures. Typst, the pinned fonts, and PyMuPDF are required.

For the fast Python-only checks:

```bash
python3 scripts/test.py --python-only
```

`--csl-only` remains an alias for compatibility. The optional metadata audit is
separate from the artifact suite:

```bash
python3 scripts/check_dependencies.py
```

It verifies exact Typst package pins and font declarations against
`tooling/toolchain.json`; it does not compile documents or inspect behavior.

## Citation-style generation

`src/bibliography/bibliography_style.csl` is the canonical CSL. Generate its
narrative-citation variant after changing the canonical style:

```bash
python3 scripts/gen_prose_csl.py
python3 scripts/gen_prose_csl.py --check
```

The generator validates the expected CSL structure and writes the generated
file atomically. Do not edit `bibliography_style_prose.csl` by hand. The unit
tests and stale-output check are part of `scripts/test.py`.

## Hayagriva investigation

The single `haya.py` command groups the previous inspection, audit, and render
workflows. Install the version embedded in Typst `0.15.1` for comparable
results:

```bash
cargo install hayagriva --version 0.10.1 --features cli
hayagriva --version
```

Use the subcommands as needed:

```bash
# Inspect the parsed YAML for one entry.
python3 scripts/haya.py inspect \
  tests/fixtures/bibliography/citation_author_rules.bib \
  silva:2023:pesquisa_alice

# Check source-field mapping watchpoints and report entry-type mappings.
python3 scripts/haya.py audit \
  tests/fixtures/bibliography/citation_author_rules.bib

# Render every reference through the canonical CSL.
python3 scripts/haya.py render \
  tests/fixtures/bibliography/citation_author_rules.bib all

# Render a grouped citation through the narrative CSL.
python3 scripts/haya.py render \
  tests/fixtures/bibliography/citation_author_rules.bib \
  silva:2023:pesquisa_alice,silva:2023:pesquisa_bruno \
  --kind citation \
  --csl src/bibliography/bibliography_style_prose.csl
```

`inspect` and `render` accept `--format biblatex|bibtex|yaml`; `audit` accepts
BibLaTeX or BibTeX because its source-field checks inspect `.bib` entries. The
renderer accepts `--kind reference|citation`; `all` is valid only for reference
lists. The audit reports potential `page`, `organization`, and month/date
mapping issues, then shows Hayagriva's entry-type mapping. These warnings are
diagnostic prompts, not a complete BibLaTeX parser, an ABNT validator, or a
substitute for checking rendered output in Typst. The command warns when its
CLI version differs from the version embedded in the pinned Typst compiler.

Keep CLI observations as implementation evidence, but verify final behavior
through the Typst artifact suite. See the
[bibliography module notes](../docs/modules/bibliography.md).

## Known Hayagriva limitation

Hayagriva 0.10.1 can leak citation author-disambiguation state into bibliography
rendering when different works share the same first-author surname and year.
A reference that should list every author can then be truncated to the first
author plus *et al.*. The fix described in
[Hayagriva issue #470](https://github.com/typst/hayagriva/issues/470) and
[PR #535](https://github.com/typst/hayagriva/pull/535) is not included in the
version embedded in Typst 0.15.1. There is no reliable CSL-only workaround in
that version that preserves the required author disambiguation and complete
reference author lists. Do not treat affected output as compliant.

# Maintenance and investigation scripts

## CSL generation and checks

`gen_prose_csl.py` generates the narrative-citation style from the canonical
`src/bibliography/bibliography_style.csl`:

```bash
python3 scripts/gen_prose_csl.py          # regenerate
python3 scripts/gen_prose_csl.py --check  # verify generated output
python3 scripts/gen_prose_csl.py --watch  # regenerate when the source changes
python3 scripts/test.py --csl-only        # generator and XML tests only
```

The XML tests verify generated CSL structure and author-list policy. They do
not run Hayagriva and cannot detect processor defects. The manual citation
fixtures under `tests/modules/bibliography/` are not PDF artifacts in
`scripts/test.py`.

## Hayagriva investigation

The `haya_*.sh` helpers inspect the BibLaTeX → Hayagriva → CSL path. Use
Hayagriva `0.10.1` to match the version embedded in Typst `0.15.1`:

```bash
cargo install hayagriva --version 0.10.1 --features cli
hayagriva --version
```

The standalone CLI does not change the Hayagriva version embedded in Typst.
Examples:

```bash
# Inspect one parsed entry.
scripts/haya_inspect.sh \
  tests/fixtures/bibliography/citation_author_rules.bib \
  silva:2023:pesquisa_alice biblatex

# Audit parsed dates and entry-type mappings.
scripts/haya_audit.sh \
  tests/fixtures/bibliography/citation_author_rules.bib biblatex

# Render all references.
scripts/haya_render.sh \
  tests/fixtures/bibliography/citation_author_rules.bib all \
  src/bibliography/bibliography_style.csl biblatex reference

# Render a grouped citation.
scripts/haya_render.sh \
  tests/fixtures/bibliography/citation_author_rules.bib \
  silva:2023:pesquisa_alice,silva:2023:pesquisa_bruno \
  src/bibliography/bibliography_style.csl biblatex citation
```

`haya_audit.sh` uses heuristics; it is not a complete BibLaTeX parser or a
bibliographic-compliance validator. Inspect parsed YAML with `haya_inspect.sh`
when a check reports a potential issue.

## Known Hayagriva limitation

Hayagriva 0.10.1 can leak citation author-disambiguation state into bibliography
rendering when different works share the same first-author surname and year.
A reference that should list every author can then be truncated to the first
author plus *et al.*. The fix described in
[Hayagriva issue #470](https://github.com/typst/hayagriva/issues/470) and
[PR #535](https://github.com/typst/hayagriva/pull/535) is not included in the
version embedded in Typst 0.15.1. There is no reliable CSL-only workaround in
that version that preserves the required author disambiguation and complete
reference author lists. See the [bibliography module notes](../docs/modules/bibliography.md)
and do not treat affected output as compliant.

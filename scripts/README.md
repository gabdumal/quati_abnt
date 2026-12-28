# Maintenance and investigation scripts

## CSL generation and checks

`gen_prose_csl.py` generates `src/bibliography/bibliography_style_prose.csl`
from the canonical `src/bibliography/bibliography_style.csl`.

```bash
python3 scripts/gen_prose_csl.py          # regenerate the prose variant
python3 scripts/gen_prose_csl.py --check  # verify the generated file is current
python3 scripts/gen_prose_csl.py --watch  # regenerate when the canonical file changes
python3 scripts/test.py --csl-only        # run generator/XML tests only
```

The XML tests verify the CSL structure and the policy that citations may use
*et al.* while bibliography entries retain every author. They do not execute
Hayagriva and therefore cannot detect processor bugs.

## Hayagriva CLI investigation

The three `haya_*.sh` scripts intentionally exercise Hayagriva's own command-line
parser and renderer. They are the lightweight investigation workflow for the
BibLaTeX → Hayagriva → CSL path. Use a CLI
version matching the project toolchain (`hayagriva 0.10.1`) when investigating
behavior that must match Typst 0.15.1. Install the matching CLI if needed:

```bash
cargo install hayagriva --version 0.10.1 --features cli
hayagriva --version
```

The Hayagriva CLI is a separate executable; installing or running it does not
change the Hayagriva version embedded in Typst.

`haya_inspect.sh` prints the parsed Hayagriva YAML for one entry:

```bash
scripts/haya_inspect.sh tests/fixtures/bibliography/citation_author_rules.bib \
  silva_alice_2023 biblatex
```

`haya_audit.sh` runs simple source-level checks and asks Hayagriva to report
parsed dates and entry-type mappings:

```bash
scripts/haya_audit.sh tests/fixtures/bibliography/citation_author_rules.bib biblatex
```

Its static checks are heuristics, not a complete BibLaTeX parser or a compliance
validator. Treat each warning as a prompt to inspect the parsed YAML with
`haya_inspect.sh`.

`haya_render.sh` renders either bibliography entries or citations using an
explicit CSL file. The default output remains the reference list, preserving
its original invocation syntax:

```bash
# Render all reference entries.
scripts/haya_render.sh tests/fixtures/bibliography/citation_author_rules.bib all \
  src/bibliography/bibliography_style.csl biblatex reference

# Render a grouped citation for the two same-surname/same-year entries.
scripts/haya_render.sh tests/fixtures/bibliography/citation_author_rules.bib \
  silva_alice_2023,silva_bruno_2023 \
  src/bibliography/bibliography_style.csl biblatex citation

# Repeat with the prose CSL.
scripts/haya_render.sh tests/fixtures/bibliography/citation_author_rules.bib \
  silva_alice_2023,silva_bruno_2023 \
  src/bibliography/bibliography_style_prose.csl biblatex citation
```

Hayagriva's CLI supports both `cite --csl` and `reference --csl`; see its
[CLI usage documentation](https://github.com/typst/hayagriva#installation).

## Pinned processor limitation

The project uses Typst 0.15.1, which embeds Hayagriva 0.10.1. Hayagriva issue
[#470](https://github.com/typst/hayagriva/issues/470) reports two related
problems with author-name disambiguation. Most importantly for this package,
when different works with first authors sharing a surname and publication year
are present in the same bibliography, citation-side name suppression can leak
into reference rendering. With a citation threshold of four authors, a
reference that should list every author can be truncated to the first author
plus *et al.*.

The state-leak fix was merged in
[PR #535](https://github.com/typst/hayagriva/pull/535) on September 26, 2026,
but it is not included in the released Hayagriva 0.10.1 used by Typst 0.15.1.
There is no reliable CSL-only workaround in 0.10.1 that both preserves
ABNT's initials-on-demand rule for ambiguous authors and guarantees complete
author lists in the references. Do not weaken the bibliography's all-author
rule to hide the processor defect.

Until the embedded processor is upgraded, keep the desired ABNT configuration
in the CSL, use the CLI scripts to reproduce and inspect affected cases, and
record same-surname/same-year cases as a known limitation. Any generated
reference list containing the truncated author list is not compliant with the
package's all-author policy and must not be treated as an accepted output.

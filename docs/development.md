# Development and validation

The repository uses a local build and artifact-validation workflow. It does not
require hosted CI, Docker, Compose, or a development container.

## Toolchain

Pinned versions are recorded in [`tooling/toolchain.json`](../tooling/toolchain.json):

| Dependency | Version / requirement |
| --- | --- |
| Typst CLI | `0.15.1` |
| Python | `3.9+` |
| PyMuPDF | Required for PDF artifact inspection |
| `glossarium` | `0.5.10` |
| `subpar` | `0.2.2` |
| `equate` | `0.3.3` |
| Package self-import | `0.3.0` |

Pin every package import in `src/`, `template/`, and `tests/` to an exact
version. The toolchain JSON is an audit manifest, not a second package
resolver. `tinymist.lock`, when present, is editor-generated workspace data.

The templates use Liberation Serif, Liberation Sans, and Liberation Mono by
default. Typst supplies New Computer Modern and New Computer Modern Math.
Fonts are not bundled. Check installed fonts with `typst fonts`, or set
`TYPST_FONT_PATHS` when running the suite:

```bash
TYPST_FONT_PATHS="$HOME/.local/share/fonts" python3 scripts/test.py
```

Use the same font files and versions when comparing rendered PDFs.

## Run the tests

Install Typst `0.15.1`, Python `3.9+`, the Liberation fonts, and PyMuPDF. Run
from the repository root:

```bash
python3 scripts/test.py
```

The suite runs Python tests and generated-CSL checks, stages the local package,
compiles registered API and metadata fixtures plus both templates, inspects
PDF structure and typography, and verifies expected compiler failures. It
writes reports and artifacts under `.build/phase-2/`.

For Python checks without Typst:

```bash
python3 scripts/test.py --python-only
```

To select another artifact directory:

```bash
python3 scripts/test.py --output-dir /path/to/output
```

The optional dependency audit is separate; it checks exact package pins and
font metadata but does not compile Typst:

```bash
python3 scripts/check_dependencies.py
```

A successful build does not establish complete ABNT compliance. Inspect PDFs
manually after changes to layout, pagination, tables, figures, headings,
footnotes, or typography. The suite checks selected artifacts, not every
standard clause or every possible user document.

## Typst API validation

Typst does not currently provide parameter type annotations for user-defined
functions. Public functions therefore use small runtime guards from
`src/common/components/validation.typ`: required-value checks, type checks,
collection checks, and dictionary-field checks. These helpers return `none`
on success and report the argument path when a value is invalid.

Keep generic guards focused on required values and accepted types. Do not
inspect content trees or reject empty content merely because it renders
nothing: a string or content block is a valid content value. Prefer Typst's
own constructors to reimplementing built-in value grammars; editorial notes
use `std.stroke(..dictionary)` to validate and normalize stroke dictionaries.

## Citation-style maintenance

`src/bibliography/bibliography_style.csl` is the canonical CSL. Regenerate its
narrative-citation variant after editing it:

```bash
python3 scripts/gen_prose_csl.py
python3 scripts/gen_prose_csl.py --check
```

The generator validates the expected CSL structure and writes the generated
file atomically. Do not edit `bibliography_style_prose.csl` by hand; the unit
tests and stale-output check are included in `scripts/test.py`.

## Hayagriva investigation

`scripts/haya.py` inspects parsed BibTeX data, reports source-field mapping
watchpoints, and renders entries through the CSL styles. Use Hayagriva `0.10.1`
for comparison with the version embedded in Typst 0.15.1:

```bash
cargo install hayagriva --version 0.10.1 --features cli
hayagriva --version
```

Examples:

```bash
# Inspect parsed YAML for one entry.
python3 scripts/haya.py inspect tests/fixtures/bibliography/citation_author_rules.bib \
  silva:2023:pesquisa_alice

# Audit source-field mappings and report entry-type mappings.
python3 scripts/haya.py audit tests/fixtures/bibliography/citation_author_rules.bib

# Render all references using the canonical CSL.
python3 scripts/haya.py render tests/fixtures/bibliography/citation_author_rules.bib all

# Render a narrative citation through the prose CSL.
python3 scripts/haya.py render tests/fixtures/bibliography/citation_author_rules.bib \
  silva:2023:pesquisa_alice,silva:2023:pesquisa_bruno \
  --kind citation --csl src/bibliography/bibliography_style_prose.csl
```

`inspect` and `render` accept `--format biblatex|bibtex|yaml`; `audit` accepts
BibLaTeX or BibTeX. `render` accepts `--kind reference|citation`; `all` is only
valid for reference lists. Warnings are diagnostic prompts, not a complete
BibTeX parser or ABNT validator. The command warns when its CLI version differs
from Typst's embedded version.

## Dependency updates

1. Update `tooling/toolchain.json` and matching package imports together.
2. Run the dependency audit when versions or font declarations change.
3. Run the full artifact suite with the proposed toolchain.
4. Inspect PDFs and compiler diagnostics; record intentional visual changes
   and unresolved limitations.
5. Update the relevant user or module guide.

Never use an unbounded `latest` compiler or unversioned package imports in the
reproducible fixture suite.

## Repository guides

- [`templates.md`](templates.md): user-facing template and metadata setup.
- [`modules/README.md`](modules/README.md): reusable module contracts.
- [`project.md`](project.md): architecture, standards policy, and known gaps.
- [`AGENTS.md`](AGENTS.md): source conventions and maintainer requirements.

# Development and validation

The project uses a local build and artifact-validation workflow. It does not
require hosted CI, Docker, Compose, or a development container.

## Toolchain

The pinned versions are recorded in [`tooling/toolchain.json`](../tooling/toolchain.json):

| Dependency | Version / requirement |
| --- | --- |
| Typst CLI | `0.15.1` |
| Python | `3.9+` |
| PyMuPDF | Required for PDF artifact inspection |
| `glossarium` | `0.5.10` |
| `subpar` | `0.2.2` |
| `equate` | `0.3.3` |
| Package self-import | `0.3.0` |

Keep every package import in `src/`, `template/`, and `tests/` pinned to an
exact version. The toolchain JSON is an audit manifest, not a second package
resolver. `tinymist.lock`, when present, is editor-generated workspace data.

The optional dependency audit checks package versions and declared font
families; it does not compile Typst:

```bash
python3 scripts/check_dependencies.py
```

## Fonts

The templates use Liberation Serif, Liberation Sans, and Liberation Mono by
default. Typst supplies New Computer Modern and New Computer Modern Math.
Fonts are not bundled or installed by this repository. Check font discovery
with `typst fonts`, or set `TYPST_FONT_PATHS` when running the tests:

```bash
TYPST_FONT_PATHS="$HOME/.local/share/fonts" python3 scripts/test.py
```

Use the same font files and versions when comparing PDF output.

## Run validation

Install Typst `0.15.1`, Python `3.9+`, the Liberation fonts, and PyMuPDF. From
the repository root, run:

```bash
python3 scripts/test.py
```

The suite:

1. Runs the Python tests for the generated prose CSL and checks that the
   generated file matches the canonical CSL.
2. Stages the working tree as a local `@preview/quati-abnt:0.3.0` package and
   compiles selected API and metadata fixtures, plus the article and
   academic-work templates.
3. Inspects generated PDFs for document structure, text, page geometry,
   bookmarks, links, selected fonts, footnote sizes, and rich-text formatting.
4. Compiles invalid-input fixtures and inspects their diagnostics.
5. Writes `verification.json` and artifacts under `.build/phase-2/`.

The artifact suite checks rendered output; it does not enforce source-code
style or certify complete ABNT compliance. Manually inspect PDFs after changes
to layout, pagination, tables, figures, headings, footnotes, or typography.

For Python tooling tests and generated-CSL checks without Typst:

```bash
python3 scripts/test.py --python-only
```

For Hayagriva's parsed data and renderer, use `scripts/haya.py`; command
reference and examples are in [`scripts/README.md`](../scripts/README.md). The
standalone citation-rule examples in `tests/modules/bibliography/` are
intentionally reviewed manually while the bibliography behavior is being
developed.

To choose another artifact directory:

```bash
python3 scripts/test.py --output-dir /path/to/output
```

The first run may need network access to fetch packages not already cached by
Typst. Later runs can use the cache offline.

## Updating dependencies

1. Change `tooling/toolchain.json` and all matching package imports together.
2. Run `scripts/check_dependencies.py` when versions, package metadata, or
   shared font declarations change.
3. Run the complete validation suite with the proposed toolchain.
4. Inspect the generated PDFs and diagnostics, and record intentional visual
   changes or unresolved limitations.
5. Update this guide and the relevant module contract.

Never use an unbounded `latest` compiler or unversioned package imports in the
reproducible fixture suite.

## Documentation map

- [`project.md`](project.md): package scope, architecture, standards baseline,
  current gaps, and reference sources.
- [`modules/`](modules/): public contracts and implementation notes for each
  reusable feature.
- [`AGENTS.md`](AGENTS.md): maintainer conventions for source changes.

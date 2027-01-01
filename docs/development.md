# Development guide

## Toolchain and checks

Pinned versions are listed in [`tooling/toolchain.json`](../tooling/toolchain.json):
Typst `0.15.1`, Python `3.9+`, `glossarium` `0.5.10`, `subpar` `0.2.2`,
`equate` `0.3.4`, and package self-import `0.3.0`. Pin every package import
in `src/`, `template/`, and `tests/`. `tinymist.lock`, when present, is
editor-generated data.

The templates use Liberation Serif, Liberation Sans, and Liberation Mono.
Fonts are not bundled. Install them or set `TYPST_FONT_PATHS` when running
tests.

Run from the repository root:

```bash
python3 scripts/gen_prose_csl.py --check
python3 scripts/check_dependencies.py
python3 scripts/test.py
```

The smoke suite checks the generated CSL, compiler version, required fonts,
and compiles the main templates plus focused regression examples, including
illustration footer/show-rule behavior and scoped breakable pagination. The
suite checks successful compilation and non-empty PDFs only; it does not
verify layout, pagination, PDF structure,
or full ABNT compliance. Use the remaining examples in `tests/examples/` for
manual compilation and PDF inspection. After changes to typography,
pagination, headings, figures, tables, or notes, inspect the resulting PDFs.

To choose an output directory:

```bash
python3 scripts/test.py --output-dir /path/to/output
```

## Typst source and comments

Use object-first names such as `font_size_of_smaller_text` and
`metadata_for_language_tag`. Name default constants with `_by_default`.
Prefer descriptive names and do not name parameters after Typst built-ins.

Start every Typst module and data file with a bilingual section comment:
`// # English Name. Nome em português.`. Use `##` for subsections.
Section-heading comments are English first and Portuguese second; other code
comments are English. End comments with periods. Preserve required shebangs
and commented-out code examples.

Comments should explain non-obvious behavior, constraints, and normative
decisions—not restate the implementation or record a changelog. When citing
a standard, identify the exact clause and distinguish a requirement or
recommendation from a Quati convention. Keep detailed normative traceability
in [`project.md`](project.md); source comments should state only the clause
needed to explain the nearby implementation.

In Typst content, interpolate variables with `#` (for example, `[#body]`).
Preserve Unicode. Keep title and bookmark content adjacent to the opening
`[` when leading whitespace affects the PDF outline.

## Public APIs and validation

Typst functions have no parameter type annotations. Validate public inputs
with the `require_*` helpers in `src/common/components/validation.typ`.
Use `none` as the sentinel for required named arguments and validate before
use. Validate nested dictionaries for required and allowed fields. Optional
fields may be absent or `none` only when the API defines them as optional.

A validation helper returns `none`; a parser must explicitly return its
validated value. Component-local validators also return `none`, including
when an optional collection is absent. Keep generic validation focused on
types and shapes; do not inspect content trees or reject empty content only
because it renders nothing. Use Typst constructors for built-in value
grammars when possible.

Dictionary membership uses `in`; use `.at(key, default: none)` for optional
fields. Diagnostics follow `Invalid argument <path>: <reason>` and identify
the invalid field or array index.

Public component APIs have at most one positional parameter: the main input,
if one is clearly distinguished. All other parameters are named. If no
argument is primary, make all parameters named. Use `doc` for a document
transformer, `body` for user content, and `it` for an element received by a
show rule. Keep configuration arguments named.

Preserve third-party records unless a component has a documented reason to
narrow them. Glossarium entries use its native fields and are passed directly
to `register-glossary` and `print-glossary`; the academic-work lists use
`invisible: true` to register references before rendering their own two-column
layout.

## Reusable modules and examples

A new reusable module in `src/` needs a matching
`tests/examples/<module>/` directory, a short README, and standalone Typst
examples for defaults and meaningful options. Add an example to the smoke
suite only when it covers a central workflow.

Document transformations expose `.apply`; reusable functions are exposed
through `.components`. Profile `configure(metadata: ...)` binds the complete
metadata once and returns `apply`, `components`, and, for academic work,
`pages`.

## Language-aware titles

Use `print_title` for visible main- and foreign-language titles. It compares
canonical language tags and applies the foreign-language treatment only when
they differ. `content_for_title` supplies language-tagged semantic document
metadata; it does not render the visible title. Register the semantic title
once and do not add a second path through native `#title()`.

Shared abstract components handle language tagging and translated-title
formatting. Do not manually wrap managed titles or abstracts in `emph`,
`text(lang: ...)`, or `foreign_language`.

## CSL and dependencies

`src/bibliography/bibliography_style.csl` is canonical. Regenerate the prose
variant after editing it:

```bash
python3 scripts/gen_prose_csl.py
python3 scripts/gen_prose_csl.py --check
```

Never edit `bibliography_style_prose.csl` by hand. For dependency updates,
change `tooling/toolchain.json` and exact package pins together, run the
dependency audit and smoke suite, then inspect PDFs.

`scripts/haya.py` is a diagnostic aid, not a complete BibLaTeX parser or ABNT
validator. Its `pipeline` preserves the source inventory and actual
BibLaTeX-to-YAML conversion, runs the built-in APA sanity renderer, renders the
project CSL directly through Hayagriva's pinned Rust API (without a PDF), and
creates a minimal Typst integration preview:

```bash
python3 scripts/haya.py pipeline tests/fixtures/bibliography/hayagriva_mapping.bib
python3 -m unittest discover -s scripts -p 'test_haya.py' -v
cargo test --manifest-path scripts/haya-csl-runner/Cargo.toml
cargo fmt --manifest-path scripts/haya-csl-runner/Cargo.toml -- --check
```

The pipeline output is written under `.build/haya/` by default. The direct
runner lives in `scripts/haya-csl-runner/`, pins Hayagriva `=0.10.1`, and
requires Cargo plus Rust `1.85.0` or newer. Cargo's build cache is placed in
`.build/haya-csl-runner-target/`. The generated `.json`, `.txt`, and `.html`
artifacts provide the CSL output associated with each bibliography key. The
HTML view preserves safe inline CSL formatting and removes active markup and
unsafe links from bibliography data. The JSON retains Hayagriva's raw HTML
serialization for diagnostics; treat it as data, not as a web page. The
plain-text view is convenient for diffs and automated assertions. Hayagriva's
`Markup` nodes are intended for Typst processing; where a style emits such
nodes, the direct serialization is diagnostic and the Typst preview remains
the integration reference.

The Hayagriva CLI conversion and Typst's embedded Hayagriva are separate
executions; compare their versions in `run.json`. If the CLI is missing,
install the version embedded by the pinned Typst compiler:

```bash
cargo install hayagriva --version 0.10.1 --features cli
```

The Typst preview additionally requires Typst `0.15.1`; `pdftotext` is
optional. `hayagriva-reference.txt` uses Hayagriva's built-in APA style
(`reference --style apa`), not the project CSL. The direct Rust runner isolates
the CSL engine; only the Typst preview confirms the project's Typst integration
and layout path. The pipeline keeps the conversion artifacts and marks the
corresponding stage as skipped when Cargo or Typst is unavailable. See
[`bibliography.md`](bibliography.md) for artifact interpretation and technical
limitations.

For the NBR 6023:2025 element matrix, project policy (including the intentional
§6.8 deviation), conversion mappings, technical limitations, and artifact
interpretation, see [`bibliography.md`](bibliography.md).

## Repository guides

- [`templates.md`](templates.md): project setup, metadata, and profile options.
- [`modules/README.md`](modules/README.md): reusable module APIs.
- [`project.md`](project.md): architecture and ABNT decision map.
- [`AGENTS.md`](AGENTS.md): instructions for assisted repository changes.

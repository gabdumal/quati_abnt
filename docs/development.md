# Development guide

## Toolchain and manual examples

Pinned versions are listed in [`tooling/toolchain.json`](../tooling/toolchain.json):
Typst `0.15.1`, Python `3.9+`, `glossarium` `0.5.10`, `subpar` `0.2.2`,
`equate` `0.3.4`, and package self-import `0.3.0`. Pin every package import
in `src/`, `template/`, and `tests/examples/`. `tinymist.lock`, when present,
is editor-generated data.

The templates use Liberation Serif, Liberation Sans, and Liberation Mono.
Fonts are not bundled. Install them or set `TYPST_FONT_PATHS` when compiling
examples manually.

Examples live in `tests/examples/` and are compiled manually with Typst. For
example:

```bash
typst compile --root . tests/examples/bibliography/reference_rules.typ .build/reference_rules.pdf
```

Bibliography `.bib` files are stored beside the Typst bibliography examples.
To inspect the CSL output of a BibLaTeX file independently from Typst, run:

```bash
python3 scripts/haya.py csl tests/examples/bibliography/reference_rules.bib
```

This writes `hayagriva-project-csl.json`, `hayagriva-project-csl.txt`, and
`hayagriva-project-csl.html` under `.build/haya/reference_rules/`. This direct
rendering is a CSL inspection artifact; it does not compile a PDF.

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
examples for defaults and meaningful options. Compile the examples manually when reviewing a module change. Keep them as
standalone documents that demonstrate the public behavior.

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
```

Never edit `bibliography_style_prose.csl` by hand. For dependency updates,
change `tooling/toolchain.json` and exact package pins together, then manually
compile the affected examples and inspect their PDFs.

`scripts/haya.py` renders a BibLaTeX file directly through Hayagriva's pinned
Rust API and Quati's canonical CSL. It does not compile Typst or create a
preview PDF:

```bash
python3 scripts/haya.py csl tests/examples/bibliography/reference_rules.bib
```

The direct runner lives in `scripts/haya-csl-runner/`, pins Hayagriva `=0.10.1`,
and requires Cargo plus Rust `1.85.0` or newer. Its build cache is placed in
`.build/haya-csl-runner-target/`. The generated
`hayagriva-project-csl.json`, `.txt`, and `.html` files contain the CSL output
for each bibliography key. The HTML view preserves safe inline CSL formatting
and removes active markup and unsafe links from bibliography data. The JSON
retains Hayagriva's raw HTML serialization for inspection; treat it as data,
not as a web page. Hayagriva's `Markup` nodes are intended for Typst processing,
so the direct serialization is an inspection aid rather than a replacement for
manually compiling the relevant example.

To regenerate the narrative-citation CSL after editing the canonical style,
run `python3 scripts/gen_prose_csl.py`. The generated
`bibliography_style_prose.csl` must not be edited by hand.

For the NBR 6023:2025 element matrix, per-entry optional-element policy,
conversion mappings, and technical limitations, see
[`bibliography.md`](bibliography.md).

## Repository guides

- [`templates.md`](templates.md): project setup, metadata, and profile options.
- [`modules/README.md`](modules/README.md): reusable module APIs.
- [`project.md`](project.md): architecture and ABNT decision map.
- [`AGENTS.md`](AGENTS.md): instructions for assisted repository changes.

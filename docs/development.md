# Development and validation

The repository uses local smoke builds and manual PDF inspection. It does not
require hosted CI, Docker, Compose, or a development container.

## Toolchain

Pinned versions are recorded in [`tooling/toolchain.json`](../tooling/toolchain.json):

| Dependency | Version / requirement |
| --- | --- |
| Typst CLI | `0.15.1` |
| Python | `3.9+` |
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

## Run the smoke checks

Install Typst `0.15.1`, Python `3.9+`, and the Liberation fonts. Run from the
repository root:

```bash
python3 scripts/test.py
```

The compact smoke suite checks the generated prose-citation CSL, verifies the
pinned compiler and required fonts, and compiles four representative documents:
the standalone citation-rules example, the custom bibliography-title example,
and both document templates. It checks only that compilation succeeds and
non-empty PDFs are produced. It does not assert spacing, pagination, PDF
structure, or individual API diagnostics.

The remaining examples under `tests/examples/` are reference documents for
manual compilation and visual inspection. Use them when reviewing a module or
layout change; do not expand the smoke suite for every example. To choose
another output directory:

```bash
python3 scripts/test.py --output-dir /path/to/output
```

The dependency audit is separate; it checks exact package pins and font
metadata but does not compile Typst:

```bash
python3 scripts/check_dependencies.py
```

A successful smoke build does not establish complete ABNT compliance. Inspect
PDFs manually after changes to layout, pagination, tables, figures, headings,
footnotes, or typography. The smoke suite is only a compilation check.

## Typst source conventions

Use object-first names for variables, parameters, and public functions, adding
qualifiers after prepositions (for example, `font_size_of_heading`,
`metadata_for_language_tag`, and `format_figure`). Prefer this
order when renaming existing identifiers. Do not repeat a component's context
in its parameters when it is already clear from the function name. Prefer
descriptive names and never name a parameter after a Typst built-in such as
`text`.

Name project-owned constants representing default values with the
`_by_default` suffix. Prefer named arguments for configuration. Parameters
with defaults are named; keep deliberate positional APIs such as the first
`doc` argument of template functions and the principal lookup keys in
`cite_in_prose(key)` and `term_from_list(key)`. Required trailing content blocks remain positional when
that is idiomatic Typst composition, as in `include_appendix(...)[body]`.

Start each Typst module or data file with a bilingual heading comment using
`// # English Name. Nome em português.`. Use additional `#` characters for
subsection headings. Section-heading comments are English first and Portuguese
second; all other code comments are English. End every comment with a period.
Do not wrap comments across multiple source lines merely to satisfy an
arbitrary column width. Preserve commented-out code examples verbatim; they
are not prose comments. Comments should explain necessary intent, constraints,
normative decisions, or non-obvious Typst behavior, not changelogs or code
that is already self-explanatory. Use corresponding heading levels in Markdown
documents. Keep required executable-script shebangs on the first line.

In Typst markup and content blocks, reference variables with `#` (for example,
`[#body]`); bare words and quoted strings are literal content. Use quoted
parameter names only when the string itself is needed, such as a diagnostic
label. Preserve Unicode diacritics in labels and Portuguese prose, comments,
sample content, and bibliography identifiers. Keep deliberately English API
and filesystem identifiers unchanged. Keep interpolated title and bookmark
content adjacent to the opening `[` when leading whitespace is significant;
newlines and indentation inside square-bracket content can affect PDF
navigation labels.

## Typst API design and validation

Typst user-defined functions do not declare parameter type annotations. Public
functions therefore use the runtime guards in
`src/common/components/validation.typ` for required values, accepted types,
collection shapes, and dictionary fields. Required configuration parameters
use a `none` sentinel and must be checked before use; optional parameters keep
meaningful defaults and validate supplied values. Validate nested dictionaries
against explicit required and allowed fields. Treat an optional key with value
`none` as omitted only when that field is genuinely optional.

Validation helpers return `none` on success. A helper that parses and returns a
value must explicitly return it after validation, so an incidental helper
result does not leak into Typst's implicit content join. Component-local
validators also return `none`, including when an optional collection is
omitted. Keep generic guards focused on required values and accepted types;
do not inspect content trees or reject empty content solely because it renders
nothing. Prefer Typst's own constructors over reimplementing built-in value
grammars; editorial-note stroke dictionaries, for example, are normalized
with `std.stroke(..dictionary)`.

Dictionary membership uses `in`; `.has()` is for Typst content introspection,
not dictionary keys. Use `.at(key, default: none)` when a dictionary field may
be absent. Validation diagnostics use the form
`Invalid argument <validation_path>: <reason>`, identify a field or index when
useful, and explain how to correct the value. Validation helpers receive the
value as `value` and its diagnostic location as `validation_path`. Avoid
redundant prefixes that merely restate that a parameter is an argument.

Pass a required `validation_path` positionally when it is a required input to
a low-level helper (for example, `require_content(value, validation_path)`).
When a higher-level helper gives that path a default such as `"person"` or
`"entries"`, omit it or override it by name (`validation_path: ...`); do not
pass a defaulted path positionally. Adapters preserve the caller's collection
name through the same `validation_path` parameter.

Public component APIs use at most one positional argument: the principal
input, when one clearly stands out. Every other parameter is named. When an
API has no single principal input (for example, a component assembled from
several independent metadata records), all of its parameters are named-only.
Required named parameters use a `none` default as a sentinel and are checked
with the relevant `require_*` helper before use.

Use `doc` for the document passed to a document-transforming function, `body`
for user-supplied content or text, and `it` for a Typst element received by a
show rule or an element-oriented helper. Do not use `it` for ordinary content
blocks. Keep configuration named. When adapting third-party data, prefer
passing the original records through unchanged unless a component has a
specific, documented need for a narrower shape.

`capitalize_first_letter(body)` accepts a string or rich Typst
content. It capitalizes the first textual character while preserving nested
formatting and link destinations. Glossary entries use Glossarium's native
fields (`key`, `short`, `long`, `plural`, `longplural`, `description`, `group`,
and `custom`). Pass the entries directly to `register-glossary` and
`print-glossary`; do not normalize or filter them through a Quati adapter.
Glossarium supports grouped entries and controls their rendering. Follow its
basic sequence: put `#show: make-glossary` before any `@key` reference, call
`register-glossary(entries)` in the main document, and call
`print-glossary(entries)` at least once for each collection. When another
component owns the visible layout, `print-glossary(entries, invisible: true)`
creates Glossarium's reference targets without displaying its glossary entries.
The academic-work abbreviation and symbol lists use that invisible mode and
then render their rows with a three-column grid: label, right-aligned em dash,
and meaning. The ABNT examples prescribe the dash as separator but not its
horizontal alignment; right alignment is a Quati typographic convention.

## Language-aware text and titles

`apply_language_to_content(body, language_tag: ...)` applies Typst language
metadata. `foreign_language(body, language_tag: ...)` adds the
project's foreign-language emphasis and delegates language tagging to the
former helper; its default language is `en-US`. Both accept content as their
first positional argument, named `body`.

Use `print_title` for every visible main- and foreign-language title, passing
the complete title metadata bundle and main-language metadata bundle. It
compares canonical language tags and applies foreign-language formatting only
when they differ. Do not add a separate foreign-title function or a boolean
that duplicates this comparison. `content_for_title(metadata_of_title: ...)`
returns language-tagged content for semantic `document(title: ...)` metadata;
it does not decide visible main-versus-foreign treatment. Register semantic
document title metadata once from the main-language bundle and do not create a
second visible rendering path with native `#title()`. Shared abstract
components apply the same language-aware treatment; do not manually wrap
managed translated titles or abstracts in `emph`, `text(lang: ...)`, or
`foreign_language`.

## Reusable module fixtures

Every new reusable module in `src/` needs a matching
`tests/examples/<module>/` directory with a short `README.md` and one or more
standalone `.typ` examples. Demonstrate default behavior and meaningful public
configuration options. Add an example to the smoke suite only when it covers
a central workflow. Keep the smoke suite limited to central workflows;
identify the remaining examples as manual-compilation and visual-inspection
examples in their README.

## Citation-style maintenance

`src/bibliography/bibliography_style.csl` is the canonical CSL. Regenerate its
narrative-citation variant after editing it:

```bash
python3 scripts/gen_prose_csl.py
python3 scripts/gen_prose_csl.py --check
```

The generator validates the CSL transformation and writes the generated file
atomically. Do not edit `bibliography_style_prose.csl` by hand; the smoke suite
runs the generator in check mode to detect an outdated generated file.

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
3. Run the smoke compilation with the proposed toolchain.
4. Inspect PDFs and compiler diagnostics manually; record intentional visual changes
   and unresolved limitations.
5. Update the relevant user or module guide.

Never use an unbounded `latest` compiler or unversioned package imports in the
reproducible fixture suite.

## Repository guides

- [`templates.md`](templates.md): user-facing template and metadata setup.
- [`modules/README.md`](modules/README.md): reusable module contracts.
- [`project.md`](project.md): architecture, standards policy, and known gaps.
- [`AGENTS.md`](AGENTS.md): instructions for LLM-assisted repository changes.

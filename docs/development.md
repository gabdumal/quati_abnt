# Development and local validation

This repository uses a local validation workflow. It does **not** require GitHub Actions, another hosted CI service, Docker, Compose, or the removed development container.

## Supported development toolchain

The initial 0.3.0 baseline is recorded in [`tooling/toolchain.json`](../tooling/toolchain.json):

| Tool/dependency | Pinned version or requirement |
| --- | --- |
| Typst CLI | `0.15.1` |
| Python | `3.9` or newer; PyMuPDF required for PDF artifact inspection |
| `quati-abnt` self-import | `0.3.0` |
| `glossarium` | `0.5.10` |
| `subpar` | `0.2.2` |
| `equate` | `0.3.3` |

Every package import in `src/`, `template/`, and `tests/` must use an exact `major.minor.patch` version. Typst's package imports already provide version pinning: the compiler requires the full package version and caches downloaded package versions. The JSON file is a repository-side audit manifest; it is not a second package resolver or a lockfile consumed by Typst. [`tinymist.lock`](../tinymist.lock), when present, is editor-generated workspace data and is not the dependency lock for this project.

The separate `scripts/check_dependencies.py` command is an optional dependency-manifest audit, not part of the artifact test suite. It checks that package imports use the versions recorded in the manifest and that declared font families and the package version agree with their metadata. It does not check Typst syntax or implementation behavior. Run it when changing package imports, the manifest, or shared font declarations:

```bash
python3 scripts/check_dependencies.py
```

Official references:

- [Typst package imports and package caching](https://typst.app/blog/2023/package-manager/)
- [Typst CLI compile options](https://man.archlinux.org/man/typst-compile.1.en)
- [Typst font discovery and `TYPST_FONT_PATHS`](https://typst.app/docs/reference/text/text/)

## Fonts

The current templates use these system font families by default:

- Liberation Serif
- Liberation Sans
- Liberation Mono

The Typst CLI includes New Computer Modern and New Computer Modern Math. The test runner checks that the three Liberation families are visible to Typst before it creates PDFs. Fonts are not bundled, downloaded, or installed by this repository. This avoids making proprietary Microsoft fonts or a project-managed font distribution part of the build.

Check what Typst can see with:

```bash
typst fonts
```

Install the Liberation families using the operating system's package manager, or point Typst at a directory containing them:

```bash
TYPST_FONT_PATHS="$HOME/.local/share/fonts" python3 scripts/test.py
```

The font family options in the templates remain available when users want to select another locally available family. For visual regression work, use the same font files and versions between runs; a matching family name alone does not guarantee matching metrics.

## Run the artifact validation suite

Install Typst `0.15.1`, Python `3.9+`, the required fonts, and PyMuPDF. Then, from the repository root, run:

```bash
python3 scripts/test.py
```

The suite is deliberately artifact-driven. It does not parse Typst source to assert implementation details, function signatures, naming conventions, formatting patterns, or syntax. Syntax and source conventions are checked through editor/compiler inspection during development. The test runner compiles representative documents and inspects the resulting PDFs and compiler-diagnostic artifacts.

The runner:

1. Verifies the local Python and pinned Typst toolchain and checks that the required fonts are available.
2. Stages the current working tree as a local `@preview/quati-abnt:0.3.0` package through Typst's `--package-path`, so generated documents use the source being edited rather than a potentially stale package-cache copy.
3. Compiles standalone module examples, representative API-use documents, metadata examples, and both populated document profiles. Every compile uses `--root` set to the repository root because fixtures import implementation files from sibling `src/` and `template/` directories.
4. Uses PyMuPDF to inspect generated PDFs: extractable content, page geometry, bookmarks, link annotations and destinations, rendered link colors, selected font families, footnote font sizes, and rich-text formatting.
5. Compiles intentional invalid-input examples and inspects the resulting compiler diagnostics. Diagnostic logs are retained as `.txt` artifacts; fixtures use valid Typst syntax and exercise user-visible validation behavior rather than checking source syntax.
6. Writes `verification.json` with toolchain details and the results of PDF and diagnostic inspection.

PyMuPDF is required, not optional, because the suite's purpose is to inspect generated PDF artifacts. Install it with:

```bash
python -m pip install pymupdf
```

Generated files are written to `.build/phase-2/` and are ignored by Git:

```text
.build/phase-2/
├── api_validated_arguments.pdf
├── academic_person_validation.pdf
├── terms_optional_none_fields.pdf
├── editorial_note_prefix_validation.pdf
├── editorial_notes_*.pdf
├── links_*.pdf
├── footnotes_*.pdf
├── foreign_text_default_language.pdf
├── validation_helpers_output.pdf
├── document_metadata_validator_output.pdf
├── prose_citation_label.pdf
├── metadata_*.pdf
├── article.pdf
├── academic_work.pdf
├── expected-failures/
│   ├── api/*.txt
│   └── metadata/*.txt
└── verification.json
```

Choose another output directory with:

```bash
python3 scripts/test.py --output-dir /path/to/output
```

The first run needs network access if a pinned third-party package is not yet present in Typst's package cache. Typst reuses cached package versions on later runs; after dependencies have been fetched, the suite can run offline.

## Previous verified local run (M1)

**Status: passed and visually reviewed (2026-12-27).** The maintainer ran the M1 suite with Typst `0.15.1` and Python `3.15.3`. The dependency audit passed across 98 Typst files and four exact package versions. Typst found all required system font families: Liberation Serif, Liberation Sans, and Liberation Mono. All four M1 compilation targets succeeded with deterministic creation timestamp `0`.

The M2/API-hardening work historically included source-pattern and public-signature assertions. Those checks have since been removed from the active suite. Current tests compile representative valid and invalid documents, then inspect generated PDFs and compiler diagnostics; historical design notes remain in `design_0_3_0.md`.

| Output | Pages | Size | Review note |
| --- | ---: | ---: | --- |
| `public_api.pdf` | 1 | 6,478 bytes | Public API smoke compilation passed |
| `reusable_features.pdf` | 2 | 30,843 bytes | 16:9 custom layout; bibliography, footnotes, and editorial notes render outside the article and academic-work profiles |
| `article.pdf` | 3 | 141,656 bytes | Rendered output reviewed; no obvious clipping, overlap, or broken glyphs |
| `academic_work.pdf` | 41 | 589,940 bytes | Rendered output reviewed; no obvious clipping, overlap, or broken glyphs |

The academic-work and article PDFs use A4 pages; the reusable-features fixture uses 454 × 255 pt pages (16:9). The PDF creation/modification timestamps are the Unix epoch because the runner intentionally uses `--creation-timestamp 0`. The generated PDFs and `verification.json` remain build artifacts and are not committed as baselines.

One nonblocking content issue was noted: the article example currently leaves the sections `Fundamentação teórica`, `Material e métodos`, `Resultados`, and `Considerações finais` empty. This does not affect the M1 compilation result, but those sections should be populated before treating the example as a complete model of academic writing. This visual review is not an ABNT compliance certification; that work belongs to the later standards-focused milestones.

The M2 runner writes to `.build/phase-2/` by default. The script sets a deterministic PDF creation timestamp to `0` unless `SOURCE_DATE_EPOCH` is set to a Unix timestamp before invoking it.

## What the artifact suite inspects

| Generated artifact | Inspection |
| --- | --- |
| `editorial_notes_*.pdf` | Visible note content, hidden-note suppression, and embedded font-family overrides |
| `links_*.pdf` | External link annotations and rendered default/override colors |
| `footnotes_*.pdf` | Embedded footnote font sizes across 10 pt, 12 pt, and 24 pt flows; hyperlink compatibility |
| `academic_person_validation.pdf` | Capitalized text, preserved emphasis/strong formatting, and hyperlink destination |
| `metadata_*.pdf` | Main- and foreign-language titles, abstracts, and keywords |
| `article.pdf`, `academic_work.pdf` | Extractable content, A4 page geometry, and PDF outline/bookmarks |
| Other positive fixture PDFs | Rendered visible content and successful PDF structure |
| `expected-failures/**/*.txt` | Actual Typst diagnostics for intentionally invalid user input |

The runner records page counts, geometry, links, bookmark counts, and selected
content checks in `verification.json`. Compilation is the build step needed to
produce the artifacts; the suite contains no tests that parse implementation
source or assert code structure and syntax. Review generated PDFs for page flow,
font substitution, heading
placement, tables, figures, footnotes, and pagination before accepting visual
changes. Do not commit baseline PDFs until their output has been reviewed and
accepted. The report does not claim that a human visual review or ABNT compliance
certification has occurred.

## Updating the toolchain or package dependencies

1. Change the target compiler or package version in `tooling/toolchain.json`.
2. Update corresponding package imports and `tooling/toolchain.json` together.
3. Run the optional `python3 scripts/check_dependencies.py` audit after changing package imports, font declarations, or package metadata.
4. Run `python3 scripts/test.py` using the proposed compiler, fonts, and PyMuPDF.
5. Inspect all generated PDFs, including module and metadata examples. Record intentional visual changes and fix regressions before accepting the update.
6. Confirm every expected-failure fixture produces its intended diagnostic artifact, including the `invalid_api` and `invalid_metadata` suites.
7. Update this document and the milestone status in [`design_0_3_0.md`](design_0_3_0.md).

Do not use an unbounded `latest` compiler or unversioned package imports for the reproducible fixture suite.


## Public API argument and validation rules

Typst only treats parameters with defaults as named parameters. Therefore, every
required configuration argument in a quati-abnt public API uses a `none`
sentinel in its signature and rejects omission at the start of the function
with an argument-specific diagnostic. For example:

```typst
#let include_opening(
  authors: none,
  document_metadata: none,
) = {
  require_array(authors, "authors", allow_empty: false)
  require_dictionary(document_metadata, "document_metadata")
  // Continue only after validation.
}
```

`none` is not a fallback for required data. It exists to make the argument
callable by name; validation must reject it when the value is mandatory.
Optional parameters may retain meaningful defaults, but every supplied value
must still be type-checked and constrained to the supported choices. Every
public API must validate all configuration arguments before using them. Nested
dictionaries are schema-checked: required fields are checked, supported fields
are enumerated, field values are validated, and unknown keys are rejected rather
than silently ignored. For an optional dictionary field, a present key whose
value is `none` is equivalent to omitting that field; required fields must still
reject `none` and empty content. When a component passes a rich record (such as
an advisor or examiner) to a narrower formatter, it must project the shared
fields explicitly rather than weakening the formatter's allowlist. Glossary
entries follow the pinned Glossarium schema: `key` is required; `short` and
`long` are semi-optional; descriptive and plural fields accept strings or
content; `group` is a string; and `custom` is opaque user data. Use
`prepare_glossary_entries` before registering entries so optional `none` values
are removed before forwarding them to Glossarium. The expected diagnostic shape is
`Invalid argument <argument_path>: <reason>`: a path such as `document_metadata.foreign_languages[1].abstract.body`
followed by a reason that tells the caller how to correct it.

The final content parameter remains a required positional/trailing content
block where that is the idiomatic Typst composition syntax (for example,
`#include_appendix(element_title: [...])[body]`). Such content blocks are not
configuration arguments and do not need to be converted into named parameters.

The bibliography feature's `cite_prose` follows Typst's native citation API:
its first argument, `key`, is required and positional, and must be a single Typst
`label` such as `<source_key>`. It does not accept a string citation key or an
array of keys. Optional citation supplements remain named:

```typst
#cite_prose(<source_key>, supplement: [p. 12])
```

### Language-aware opening and abstracts

Do not manually wrap translated titles or foreign-language abstracts in
`#emph`, `#text(lang: ...)`, or `#foreign_text`. Use the single `print_title`
function for every visible title. Pass `title_language_metadata` as the complete
language bundle for the title being rendered and `main_language` as the
document's complete main-language bundle. The function compares their
canonical language tags and applies `foreign_text` only when they differ.
Do not create a separate foreign-title helper or add a boolean formatting flag
to decide whether a title is foreign. The language metadata is the source of
truth. The shared abstract component applies the corresponding language-aware
treatment to foreign-language abstracts. `get_title_content` accepts the same
`title_language_metadata` bundle and returns language-tagged title content for
the semantic `document(title: ...)` metadata; it does not choose visible
main-versus-foreign formatting.

The standalone `foreign_text` helper defaults to `language_tag: "en-US"`.
Pass a `language_tag` explicitly only when the passage uses another language.
Use it for individual foreign words or passages outside the managed title and
abstract APIs. Both `with_language` and `foreign_text` take content as their
first positional argument, named `it`. Language metadata is applied exclusively
by `with_language(it, language_tag: ...)`; `foreign_text` delegates to that helper
and adds emphasis without rebuilding the language-aware text element.


### Template function calls

All document `template` functions receive `doc` as their first positional argument.
Configuration remains named, for example `template(doc, document_metadata: metadata)`.
Do not pass the document as `doc: ...`.


For `with_language` and `foreign_text`, the content block is the first positional
argument named `it`. The `language_tag` named argument of `foreign_text` defaults to `"en-US"`, so English passages can be
written as `#foreign_text[an English phrase]`. Supply `language_tag: "pt-BR"`
(or another supported tag) only when the passage uses another language.


### Base typography and relative sizes

The ABNT profiles establish `base_font_size` as the document-wide text size; its
standard default is 12 pt. The common template also resets heading and title
text styles to that baseline before their component-specific formatting runs.
Relative values such as `font_size_for_common_text` (`1em`) and
`font_size_for_larger_text` are then resolved against the active baseline.
Heading formatting should use those relative style values directly rather than
read a `base_font_size_state`: the style context already carries the value.
Reusable modules must not impose the ABNT baseline; they derive relative values
from the flow in which they are used. Keep the global baseline and the heading/
title normalization rules unless a rendered regression test proves one is
unnecessary.

### Footnote typography and content flows

Typst lays out `footnote.entry` using the style of its containing content flow.
A local `set text(size: ...)` around an individual `#footnote` call may not
reach the footnote entry at the page bottom. Define the footnote-entry show rule
before page content, and establish the flow's text size before its content.
Footnote-entry properties must be uniform across a page run; when a later run
needs a different base size, use an explicit page break before setting it.

Typst 0.15.1's `FootnoteEntry::show_set` applies `text(size: 0.85em)` to the
entry before the package's show rule runs. Applying `font_size_for_smaller_text`
(0.916667em) directly would compound the factors and yield 0.779167 of the body
size. The `footnotes` module divides the shared factor by 0.85 before applying
it, yielding the intended 0.916667 of the body size. This implementation detail
is documented in the [pinned Typst source](https://github.com/typst/typst/blob/v0.15.1/crates/typst-library/src/model/footnote.rs#L1454-L1466)
and must be revisited when upgrading the compiler. The module must not read
`base_font_size_state` or assume a 12 pt document.

The footnote fixtures carry unique text anchors. The artifact suite uses PyMuPDF
to extract embedded font sizes and verifies 11 pt footnotes in a 12 pt flow,
approximately 9.167 pt in a 10 pt flow, and 22 pt in a 24 pt slide presentation.
PyMuPDF is a required test dependency; the 24 pt fixture remains independent of
both ABNT profiles.

The `links` module can be composed with `footnotes`: links styles the running
footnote marker and links (including the backlink generated by the footnotes
renderer), while footnotes styles `footnote.entry`. Keep both transformations
at the beginning of the document, before page content. The integration fixtures
cover both configuration orders, and the ABNT profiles use links before footnotes.

### Validation helper return contract

All `require_*` helpers validate their input and return `none` on success. They
must not leak validated values into Typst's implicit code-block join. For example,
`parse_language_tag` must return its language dictionary without a string emitted
by an earlier `require_string` call. Components that need to return validated data
must explicitly return that data after validation. The `validation_helpers_output` example invokes these helpers in a compiled
document; the PDF inspector checks the visible result for unintended output.

## Typst dictionary key checks

Typst dictionaries do not provide a `.has()` method. Test for an optional or
required key with the `in` operator, for example `"gender" in person` or
`field in entry`; use `.at(key, default: none)` when retrieving a key that may
be absent. The `.has()` method is appropriate for Typst content introspection, but not for
dictionary key membership. Use the `in` operator for dictionaries. Treat this as
a source-review convention; the test runner does not scan implementation text.

## Component validator return behavior

Component-local validators such as `validate_note_prefixes` must return `none` on
success, including when optional collections are omitted. Returning a validated
array from a standalone call in a component that later returns content causes
Typst to join the array with that content. The `editorial_note_prefix_validation` example renders omitted prefixes,
multiple prefixes, and status-note composition. Its generated PDF is inspected
alongside the standalone module examples in `tests/modules/`.

## Source, formatting, and contribution conventions

Keep the current source conventions intact when adding or revising components:

- Every Typst module or data file starts with a file-identifying comment in the form `// # English Name. Nome em português.` The first-level file heading has one `#`; nested comment headings use additional `#` characters (`// ##`, `// ###`, and so on). For the starter metadata files, use the exact heading `// # Academic Work Metadata. Metadados para Trabalho Acadêmico.` Markdown documents use the equivalent heading hierarchy (`#`, `##`, `###`). Executable scripts may retain a required shebang as their first line.
- Use descriptive function and parameter names. Do not use the name of a Typst built-in function (such as `text`) as a local parameter. Preserve established Typst content-block conventions: `capitalize_first_letter(it)` intentionally names its required positional argument `it`; it accepts either a string or Typst content and capitalizes only the first textual character while preserving nested content formatting.
- Prefer named arguments for configuration. In Typst, a parameter with a default is a named parameter. Required configuration parameters should use a `none` sentinel and be passed by name. Keep only deliberate positional exceptions positional: a template's document argument `doc`, native `cite_prose(key)` label, and content-block arguments such as `with_language(it, language_tag: ...)` and
`foreign_text(it, language_tag: ...)`. A parameter that has a default must not be passed positionally; for example, call `get_person_name_fields(person: advisor)`.
- In Typst content, interpolate variables with `#` (`[#body]`). A quoted name such as `"body"` is a literal string, not a reference to the variable; use quoted names only where a literal is required, such as a validation diagnostic path.
- Keep author-name components separated by one ordinary space. Do not add a `name_separator` variable or double spaces. In title/subtitle output, place the colon immediately after the title and retain one space after the colon. Typst treats markup line breaks as whitespace, so keep punctuation adjacent to the preceding expression instead of placing it after a line break that inserts an unwanted space.
- Use one `print_title` function for both main- and foreign-language titles. Its named parameters are `title_language_metadata` (the complete bundle for the title being rendered), `main_language` (the document's complete main-language bundle), and optional `with_weight`. It compares canonical language tags and applies `foreign_text` only to a title whose language differs from the document's main language. Do not add `print_title_entry`, an `emphasize` switch, or another flag that duplicates the language comparison.
- Keep changes limited to the requested behavior. The latest user-provided archive is the baseline: do not restore code from an earlier generated patch, undo manual edits, or include unrelated cleanups. Before delivery, inspect the complete diff against that baseline and confirm that unrelated files and user changes remain untouched.

These are source-review conventions, not automated test assertions. Use editor/compiler diagnostics and human inspection to review source syntax and style; use the artifact suite to verify rendered behavior.

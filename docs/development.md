# Development and local validation

This repository uses a local validation workflow. It does **not** require GitHub Actions, another hosted CI service, Docker, Compose, or the removed development container.

## Supported development toolchain

The initial 0.3.0 baseline is recorded in [`tooling/toolchain.json`](../tooling/toolchain.json):

| Tool/dependency | Pinned version or requirement |
| --- | --- |
| Typst CLI | `0.15.1` |
| Python | `3.9` or newer; standard library only |
| `quati-abnt` self-import | `0.3.0` |
| `glossarium` | `0.5.10` |
| `subpar` | `0.2.2` |
| `equate` | `0.3.3` |

Every package import in `src/`, `template/`, and `tests/` must use an exact `major.minor.patch` version. Typst's package imports already provide version pinning: the compiler requires the full package version and caches downloaded package versions. The JSON file is a repository-side audit manifest; it is not a second package resolver or a lockfile consumed by Typst. [`tinymist.lock`](../tinymist.lock), when present, is editor-generated workspace data and is not the dependency lock for this project.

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

## Run the local validation suite

Install Typst `0.15.1`, Python `3.9+`, and the required fonts. Then, from the repository root, run:

```bash
python3 scripts/check_dependencies.py
python3 scripts/test.py
```

The dependency check compares every package reference in `src/`, `template/`, `tests/`, `docs/`, and `README.md` against `tooling/toolchain.json`, rejects unpinned or conflicting versions, checks the declared font families, and checks that the package's own version matches `typst.toml`.

Validation helpers are assertion-only: successful `require_*` and `validate_*` calls return `none`. In particular, `validate_document_metadata` must not return the metadata dictionary. Callers use the original metadata value after validation; returning a dictionary from a standalone validation expression would make Typst join that dictionary with subsequent state-update content or the rendered document. The `document_metadata_validator_is_silent` fixture protects this contract, and compiling the full academic-work and article starters also exercises the validator in their templates.

The test runner then:

1. Verifies the exact Typst compiler version and required fonts.
2. Checks the source contract: one canonical `document` title from `main_language`, one shared `print_title` renderer for main- and foreign-language visible titles, and shared heading supplements in the common layer.
3. Stages the current working tree as a local `@preview/quati-abnt:0.3.0` package through Typst's `--package-path`, so tests compile the source being edited rather than an older copy in the normal package cache.
4. Compiles the public API smoke fixture and a custom, slide-like document using reusable features without either document profile.
5. Compiles metadata fixtures for one main-language bundle and multiple foreign-language title/abstract bundles.
6. Compiles the populated article and academic-work starters.
7. Compiles negative fixtures and requires the expected validation errors for malformed metadata, missing required arguments, unsupported enum values, invalid dimensions, malformed nested dictionaries, incorrect types, and missing required content.
8. Writes a verification report containing toolchain, package, font, successful output, and expected-failure information.

Generated files are written to `.build/phase-2/` and are ignored by Git:

```text
.build/phase-2/
├── public_api.pdf
├── reusable_features.pdf
├── metadata_single_abstract.pdf
├── metadata_multiple_languages.pdf
├── article.pdf
├── academic_work.pdf
├── expected-failures/   # No PDFs; each source must fail with its expected message.
└── verification.json
```

You can choose another output directory with:

```bash
python3 scripts/test.py --output-dir /path/to/output
```

The first run needs network access if a pinned third-party package is not yet present in Typst's package cache. Typst reuses cached package versions on later runs; after dependencies have been fetched, the suite can run offline.

## Previous verified local run (M1)

**Status: passed and visually reviewed (2026-12-27).** The maintainer ran the M1 suite with Typst `0.15.1` and Python `3.15.3`. The dependency audit passed across 98 Typst files and four exact package versions. Typst found all required system font families: Liberation Serif, Liberation Sans, and Liberation Mono. All four M1 compilation targets succeeded with deterministic creation timestamp `0`.

The M2 implementation extends the runner with metadata success fixtures, expected-failure fixtures, source-level checks for canonical title and shared heading semantics, and a signature audit covering the public module functions. The API-hardening follow-up adds argument-validation fixtures for required named arguments, invalid enum values, incorrect value types, invalid width values, malformed stroke/style dictionaries, unknown nested fields, and required collection entries. The audit ensures that configuration parameters are named and have defaults; only a final content-block argument may remain positional. These additions require a fresh run of `python3 scripts/test.py`; the previous M1 report does not validate the M2/API-hardening additions.

| Output | Pages | Size | Review note |
| --- | ---: | ---: | --- |
| `public_api.pdf` | 1 | 6,478 bytes | Public API smoke compilation passed |
| `reusable_features.pdf` | 2 | 30,843 bytes | 16:9 custom layout; bibliography, footnotes, and editorial notes render outside the article and academic-work profiles |
| `article.pdf` | 3 | 141,656 bytes | Rendered output reviewed; no obvious clipping, overlap, or broken glyphs |
| `academic_work.pdf` | 41 | 589,940 bytes | Rendered output reviewed; no obvious clipping, overlap, or broken glyphs |

The academic-work and article PDFs use A4 pages; the reusable-features fixture uses 454 × 255 pt pages (16:9). The PDF creation/modification timestamps are the Unix epoch because the runner intentionally uses `--creation-timestamp 0`. The generated PDFs and `verification.json` remain build artifacts and are not committed as baselines.

One nonblocking content issue was noted: the article example currently leaves the sections `Fundamentação teórica`, `Material e métodos`, `Resultados`, and `Considerações finais` empty. This does not affect the M1 compilation result, but those sections should be populated before treating the example as a complete model of academic writing. This visual review is not an ABNT compliance certification; that work belongs to the later standards-focused milestones.

The M2 runner writes to `.build/phase-2/` by default. The script sets a deterministic PDF creation timestamp to `0` unless `SOURCE_DATE_EPOCH` is set to a Unix timestamp before invoking it.

## What the suite verifies

| Target | Purpose |
| --- | --- |
| `tests/fixtures/public_api.typ` | Resolve public namespaces and M2 metadata/title exports from the package root |
| `tests/fixtures/reusable_features.typ` | Demonstrate reusable features in a custom page layout without article/academic-work initialization |
| `tests/fixtures/metadata/single_abstract.typ` | Verify the main-language title/abstract bundle with no foreign-language bundles |
| `tests/fixtures/metadata/multiple_languages.typ` | Verify multiple foreign-language bundles, paired title/abstract ordering, language rendering, and section supplements |
| `tests/fixtures/api/validated_arguments.typ` | Exercise valid named arguments, explicit optional values, stroke dictionaries, and positive length/ratio/relative widths |
| `tests/fixtures/invalid_metadata/*.typ` | Verify metadata validation rejects invalid cases with specific diagnostics |
| `tests/fixtures/invalid_api/*.typ` | Verify public APIs reject missing arguments, invalid values, invalid widths, and malformed nested dictionaries with specific diagnostics |
| `template/article/main.typ` | End-to-end article starter compilation |
| `template/academic_work/main.typ` | End-to-end academic-work starter compilation |

Compilation is a necessary check, not proof of visual or ABNT compliance. Review generated PDFs for page flow, font substitution, heading placement, tables, figures, footnotes, and pagination before using them as visual baselines. Do not commit baseline PDFs until their output has been reviewed and accepted. The `verification.json` file records build inputs; it does not claim visual verification.

## Updating the toolchain or package dependencies

1. Change the target compiler or package version in `tooling/toolchain.json`.
2. Update every corresponding package import in the same patch.
3. Run `python3 scripts/check_dependencies.py`.
4. Run `python3 scripts/test.py` using the proposed compiler and fonts.
5. Inspect all generated PDFs, including the new metadata fixtures. Record intentional visual changes and fix regressions before accepting the update.
6. Confirm every expected-failure fixture reports its intended validation message, including the `invalid_api` and `invalid_metadata` suites.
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
abstract APIs. Its content block is the first positional argument. Language
metadata is applied exclusively by `with_language`; `foreign_text` delegates to
that helper and adds emphasis without rebuilding the language-aware text element.


### Template function calls

All document `template` functions receive `doc` as their first positional argument.
Configuration remains named, for example `template(doc, document_metadata: metadata)`.
Do not pass the document as `doc: ...`.


For `foreign_text`, the content block is the first positional argument. Its
`language_tag` named argument defaults to `"en-US"`, so English passages can be
written as `#foreign_text[an English phrase]`. Supply `language_tag: "pt-BR"`
(or another supported tag) only when the passage uses another language.


### Validation helper return contract

All `require_*` helpers are assertion-only and return `none` on success. They must
not leak validated values into Typst's implicit code-block join. For example,
`parse_language_tag` must return its language dictionary without a string emitted
by an earlier `require_string` call. Components that need to return validated data
must explicitly return that data after validation. The `validation_helpers_are_silent`
fixture checks this contract and imports the academic-work terms module that
previously exposed the parser error.

## Typst dictionary key checks

Typst dictionaries do not provide a `.has()` method. Test for an optional or
required key with the `in` operator, for example `"gender" in person` or
`field in entry`; use `.at(key, default: none)` when retrieving a key that may
be absent. The only `.has()` uses retained in the source inspect Typst content
fields, not dictionaries. The local test runner enforces this distinction and
includes a negative fixture for a missing abbreviation-list key.

## Assertion-only component validators

Component-local validators such as `validate_note_prefixes` must return `none` on
success, including when optional collections are omitted. Returning a validated
array from a standalone call in a component that later returns content causes
Typst to join the array with that content. The
`editorial_note_prefix_validation` fixture covers omitted prefixes, multiple
prefixes, and status-note prefix composition. Module-level examples and
configuration contracts live in `tests/modules/` and are compiled separately.

## Source, formatting, and contribution conventions

Keep the current source conventions intact when adding or revising components:

- Every Typst module or data file starts with a file-identifying comment in the form `// # English Name. Nome em português.` The first-level file heading has one `#`; nested comment headings use additional `#` characters (`// ##`, `// ###`, and so on). For the starter metadata files, use the exact heading `// # Academic Work Metadata. Metadados para Trabalho Acadêmico.` Markdown documents use the equivalent heading hierarchy (`#`, `##`, `###`). Executable scripts may retain a required shebang as their first line.
- Use descriptive function and parameter names. Do not use the name of a Typst built-in function (such as `text`) as a local parameter. Preserve established Typst content-block conventions: `capitalize_first_letter(it)` intentionally names its required positional argument `it`; do not rename it to `body` or another name.
- Prefer named arguments for configuration. In Typst, a parameter with a default is a named parameter. Required configuration parameters should use a `none` sentinel and be passed by name. Keep only deliberate positional exceptions positional: a template's document argument `doc`, native `cite_prose(key)` label, and content-block arguments such as `foreign_text(it, language_tag: ...)`. A parameter that has a default must not be passed positionally; for example, call `get_person_name_fields(person: advisor)`.
- In Typst content, interpolate variables with `#` (`[#body]`). A quoted name such as `"body"` is a literal string, not a reference to the variable; use quoted names only where a literal is required, such as a validation diagnostic path.
- Keep author-name components separated by one ordinary space. Do not add a `name_separator` variable or double spaces. In title/subtitle output, place the colon immediately after the title and retain one space after the colon. Typst treats markup line breaks as whitespace, so keep punctuation adjacent to the preceding expression instead of placing it after a line break that inserts an unwanted space.
- Use one `print_title` function for both main- and foreign-language titles. Its named parameters are `title_language_metadata` (the complete bundle for the title being rendered), `main_language` (the document's complete main-language bundle), and optional `with_weight`. It compares canonical language tags and applies `foreign_text` only to a title whose language differs from the document's main language. Do not add `print_title_entry`, an `emphasize` switch, or another flag that duplicates the language comparison.
- Keep changes limited to the requested behavior. The latest user-provided archive is the baseline: do not restore code from an earlier generated patch, undo manual edits, or include unrelated cleanups. Before delivery, inspect the complete diff against that baseline and confirm that unrelated files and user changes remain untouched.

The local source-contract tests intentionally protect these conventions. Update a test only when the maintainer changes the corresponding convention; do not make implementation changes merely to satisfy an assertion that contradicts the current source or these documented rules.

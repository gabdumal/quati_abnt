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

The suite has two stages. First, Python unit tests validate the XML-aware CSL prose-style generator and verify that the committed generated CSL matches its canonical source. Second, the artifact suite compiles Typst examples and inspects the resulting PDFs and compiler-diagnostic artifacts. The PDF stage does not parse Typst source to assert implementation details, function signatures, naming conventions, formatting patterns, or syntax; Typst syntax and source conventions are verified through compilation and editor review.

The runner:

1. Verifies the local Python version, runs `tests/test_gen_prose_csl.py`, and checks that `bibliography_style_prose.csl` is up to date with `bibliography_style.csl`.
2. Verifies the pinned Typst toolchain and checks that the required fonts are available.
3. Stages the current working tree as a local `@preview/quati-abnt:0.3.0` package through Typst's `--package-path`, so generated documents use the source being edited rather than a potentially stale package-cache copy.
4. Compiles standalone module examples (except the manually reviewed `bibliography/citation_author_rules.typ` example), representative API-use documents, metadata examples, and both populated document profiles. Every compile uses `--root` set to the repository root because fixtures import implementation files from sibling `src/` and `template/` directories.
5. Uses PyMuPDF to inspect generated PDFs: extractable content, page geometry, bookmarks, link annotations and destinations, rendered link colors, selected font families, footnote font sizes, and rich-text formatting.
6. Compiles intentional invalid-input examples and inspects the resulting compiler diagnostics. Diagnostic logs are retained as `.txt` artifacts; fixtures use valid Typst syntax and exercise user-visible validation behavior rather than checking source syntax.
7. Writes `verification.json` with toolchain details and the results of PDF and diagnostic inspection.

The PDF artifact stage requires PyMuPDF. Install it with:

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
├── api_bibliography_configure.pdf
├── bibliography_defaults.pdf
├── bibliography_element_title.pdf
├── metadata_*.pdf
├── article.pdf
├── academic_work.pdf
├── expected-failures/
│   ├── api/*.txt
│   └── metadata/*.txt
└── verification.json
```

For CSL XML checks only (including the citation-versus-reference author policy), run:

```bash
python3 scripts/test.py --csl-only
```

This runs the generator's XML unit tests and checks that the generated prose CSL
is current. It does not require Rust, Typst, or PyMuPDF.

For direct inspection of the pinned Hayagriva CLI behavior without compiling
PDFs, use the three `scripts/haya_*.sh` helpers. Their invocation examples and
the known Hayagriva 0.10.1 limitation are documented in
[`scripts/README.md`](../scripts/README.md). The manual
`tests/modules/bibliography/citation_author_rules.typ` file remains available to
inspect integration with Typst's `cite` and bibliography APIs.

Choose another output directory with:

```bash
python3 scripts/test.py --output-dir /path/to/output
```

The first run needs network access if a pinned third-party package is not yet present in Typst's package cache. Typst reuses cached package versions on later runs; after dependencies have been fetched, the suite can run offline.

## Historical baseline

The old M0–M7 plan and its verification snapshots are preserved in
[`design_0_3_0.md`](design_0_3_0.md). Its fixture names and build measurements
are historical and must not be used as the current test inventory. The active
suite is defined by `scripts/test.py`; the current outputs are written to
`.build/phase-2/` and described by `verification.json`.

## What the artifact suite inspects

| Generated artifact | Inspection |
| --- | --- |
| `editorial_notes_*.pdf` | Visible note content, hidden-note suppression, and embedded font-family overrides |
| `links_*.pdf` | External link annotations and rendered default/override colors |
| `footnotes_*.pdf` | Embedded footnote font sizes across 10 pt, 12 pt, and 24 pt flows; hyperlink compatibility |
| `academic_person_validation.pdf` | Capitalized text, preserved emphasis/strong formatting, and hyperlink destination |
| `prose_citation_label.pdf`, `api_bibliography_configure.pdf` | Default and configured bibliography API, narrative citations, and page supplements |
| `bibliography_*.pdf` | Standalone bibliography defaults, custom title, and links compatibility |
| `metadata_*.pdf` | Main- and foreign-language titles, abstracts, and keywords |
| `article.pdf`, `academic_work.pdf` | In-template bibliography, extractable content, A4 geometry, and PDF outline/bookmarks |
| Other positive fixture PDFs | Rendered visible content and successful PDF structure |
| `expected-failures/**/*.txt` | Actual Typst diagnostics for intentionally invalid user input |

The runner records page counts, geometry, links, bookmark counts, and selected
content checks in `verification.json`. The Python unit tests also inspect the
CSL XML transformation and its invariants; they do not replace rendered-output
verification. Review generated PDFs for page flow,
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


## Source review and module contracts

The CSL generator has dedicated structural unit tests. The Typst artifact suite
verifies compilation and generated output rather than parsing Typst source for
implementation structure. Review Typst source conventions with the editor and
compiler.
The repository-wide maintainer rules are consolidated in
[`AGENTS.md`](AGENTS.md); current public behavior and examples are documented
under [`modules/`](modules/). Keep module-specific API details in those module
contracts instead of duplicating them here.

# Instructions for LLM-assisted changes

These instructions define how an LLM must inspect, modify, test, and deliver changes to this repository. They are maintainer requirements, not optional suggestions.

## 1. Establish the exact baseline

- Treat the most recently supplied project archive or working tree as the sole source of truth.
- Inspect that baseline before editing. Do not start from an older archive, an earlier generated patch, or a remembered version of a file.
- Preserve all manual edits already present in the baseline, including edits that differ from previous assistant-generated patches.
- Do not reapply, restore, or recreate earlier changes unless the current request explicitly asks for them.
- Make only the changes required by the current request and the tests/documentation necessary to protect those changes. Do not bundle unrelated refactors, formatting changes, or cleanup.

## 2. Typst source conventions

- Start every Typst module or data file with a comment naming that file/module: `// # English Name. Nome em português.` Use one `#` for the main file heading, two for a subsection (`// ##`), three for a sub-subsection (`// ###`), etc. The starter metadata files use `// # Academic Work Metadata. Metadados para Trabalho Acadêmico.` Markdown files use the corresponding Markdown heading levels. A required executable-script shebang remains the first line of that script.
- Prefer descriptive function and parameter names. Never name a parameter after a Typst built-in function such as `text`.
- Prefer named arguments for configuration. Typst parameters with defaults are named; do not pass them positionally. Required named configuration arguments use a `none` sentinel and are validated explicitly. Retain deliberate positional APIs such as the first `doc` argument of template functions and the label argument of `cite_prose(key)`.
- Use one shared `print_title` function for every visible main- and foreign-language title. Pass `title_language_metadata` (the title's complete language bundle) and `main_language` (the document's complete main-language bundle); compare their canonical language tags inside the function and apply `foreign_text` only when they differ. Do not create a separate foreign-title function or a boolean emphasis/language flag. Keep semantic `document(title: ...)` metadata registered once from the main-language bundle; do not use native `#title()` as a separate visible rendering path.
- In markup/content blocks, reference variables using `#` (for example, `[#body]`). A bare word or quoted string is literal content, not variable interpolation. Quoted parameter names are appropriate only as literal diagnostic labels or other actual string values.
- Preserve Unicode diacritics in Typst labels when they belong to the identifier (for example, `<apêndice:instrumento>`); do not transliterate them unnecessarily.
- Keep interpolated title and bookmark content adjacent to the opening `[` when leading whitespace is significant. Newlines and indentation inside square-bracket content are content whitespace and can become part of PDF navigation labels.
- Keep language responsibilities separate: `with_language(it, language_tag: ...)` owns Typst language metadata (`lang`, `script`, and `region`); `foreign_text(it, language_tag: ...)` owns foreign-text emphasis and delegates language tagging to `with_language`. Both functions take content as their first positional argument, named `it`. Do not parse language tags or construct `text(lang: ...)` independently in `foreign_text`.

## 3. Comments and documentation

- Comments should explain only necessary intent, constraints, or non-obvious Typst behavior. Never use code comments as a changelog or to describe how the implementation differs from an earlier state. Omit comments when descriptive names and the code already make the behavior clear.
- Use the file-heading convention and heading depth consistently. A file's main heading uses a single `#`; subsection headings use more `#` characters.
- When a change adds or changes a public API, document its parameter names, positional/named behavior, defaults, and language/formatting semantics in the appropriate development documentation.
- Record recurring maintainer requirements here so future LLM changes can follow them without relying on chat history.

## 4. Artifact tests and source inspection

Run the artifact suite from the repository root:

```bash
python3 scripts/test.py
```

The optional `python3 scripts/check_dependencies.py` command audits package-version and font metadata consistency. It is separate from the artifact suite and does not test source syntax or implementation behavior.

The suite requires the pinned Typst version, declared fonts, and PyMuPDF. It compiles representative documents and inspects generated PDFs and compiler-diagnostic artifacts. It must not parse implementation source to assert function signatures, naming conventions, formatting patterns, internal state usage, or syntax. Syntax and source conventions are checked through editor/compiler inspection during development.

Do not claim compilation passed if Typst is missing or if the runner stopped before compiling the fixtures. Report separately artifact-build and artifact-inspection results.

Before creating the patch:

1. Review the full diff and confirm every changed file is required by the current request.
2. Search for obsolete parameter names and call sites; do not add source-pattern tests.
3. Confirm that manual baseline changes have not been reverted.
4. Generate the patch against the exact baseline supplied for this task.
5. Apply the patch to a clean copy of that baseline with `git apply --check` (and preferably `git apply`) to verify that it is usable.

## 5. Required LLM delivery format

Deliver only:

1. The Git `.patch` file.
2. The exact application command in this form: `git apply ~/Downloads/<name>.patch`.
3. The commands required to test the project.
4. A brief explanation of what the patch changes and an honest verification summary.

Do not deliver a replacement ZIP, full source tree, unrelated generated artifacts, or multiple alternative patches. Do not invent a path or claim a patch was checked unless the exact file exists and was tested against the current baseline. Make it explicit when full Typst compilation could not be run.

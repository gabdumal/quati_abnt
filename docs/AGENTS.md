# Instructions for LLM-assisted changes

These instructions define how an LLM must inspect, modify, test, and deliver changes to this repository. They are maintainer requirements, not optional suggestions.

## 1. Establish the exact baseline

- Treat the most recently supplied project archive or working tree as the sole source of truth.
- Inspect that baseline before editing. Do not start from an older archive, an earlier generated patch, or a remembered version of a file.
- Preserve all manual edits already present in the baseline, including edits that differ from previous assistant-generated patches.
- Do not reapply, restore, or recreate earlier changes unless the current request explicitly asks for them.
- Make only the changes required by the current request and the tests/documentation necessary to protect those changes. Do not bundle unrelated refactors, formatting changes, or cleanup.

## 2. Typst source conventions

- Name variables, parameters, and public functions with the main object or action first. Add qualifiers after prepositions (`font_size_of_heading`, `metadata_for_language_tag`, `format_figure_for_document`, `color_of_hyperlinks`). Prefer this order consistently when renaming existing identifiers; avoid adjective-first or reversed constructions when the same meaning can be expressed object-first. Do not repeat a function’s context in a parameter when that context is already clear: use `entries` inside `include_glossary` and `prefixes` inside a note component, rather than repeating the surrounding component name. Prefer a short contextual name such as `validation_path` over a generic name that does not explain the path's purpose.

- Start every Typst module or data file with a comment naming that file/module: `// # English Name. Nome em português.` Use one `#` for the main file heading, two for a subsection (`// ##`), three for a sub-subsection (`// ###`), etc. The starter metadata files use `// # Academic Work Metadata. Metadados para Trabalho Acadêmico.` Markdown files use the corresponding Markdown heading levels. A required executable-script shebang remains the first line of that script.
- Prefer descriptive function and parameter names. Never name a parameter after a Typst built-in function such as `text`.
- Name project-owned constants representing default values with a consistent `_by_default` suffix (for example, `font_size_of_document_by_default` and `fill_of_editorial_note_by_default`). Keep built-in Typst parameter names such as `default:` unchanged.
- Prefer named arguments for configuration. Typst parameters with defaults are named; do not pass them positionally. Required named configuration arguments use a `none` sentinel and are validated explicitly. Retain deliberate positional APIs such as the first `doc` argument of template functions and the label argument of `cite_in_prose(key)`.
- In markup/content blocks, reference variables using `#` (for example, `[#body]`). A bare word or quoted string is literal content, not variable interpolation. Quoted parameter names are appropriate only as literal diagnostic labels or other actual string values.
- Preserve Unicode diacritics in Typst labels when they belong to the identifier (for example, `<apêndice:instrumento>`); do not transliterate them unnecessarily.
- In Portuguese prose, comments, sample content, labels, and bibliography identifiers, preserve standard orthography with Unicode diacritics and cedilla; do not transliterate Portuguese words to ASCII. Keep deliberately English API and filesystem identifiers unchanged.
- Keep interpolated title and bookmark content adjacent to the opening `[` when leading whitespace is significant. Newlines and indentation inside square-bracket content are content whitespace and can become part of PDF navigation labels.

### Supplementary material

- Appendix and annex semantics belong to the standalone `supplementary_material` namespace, not `common` or a document profile. `include_appendix(title: ..., label: ..., lettered: ...)[body]` and `include_annex(...)` emit a level-one, numbered-by-letter semantic heading. Each category has its own counter. `lettered` defaults to `true`; `false` is intended only for a single appendix/annex under NBR 6029:2023 §§4.2.3.4–5. The module does not set font, capitalization, alignment, leading, paragraph spacing, page breaks, or pagination. Profile heading rules must format the emitted heading.
- NBR 14724:2024 §§4.2.3.3–4 and NBR 15287:2025 §§4.2.3.3–4 require the uppercase designation, consecutive uppercase letters, dash, title, and the same typographic emphasis as a primary section. NBR 6022:2018 §§5.3.3–4 additionally requires centering. NBR 6029:2023 §§4.2.3.4–5 adds letters only when there is more than one item in the respective sequence. Do not encode profile-specific spacing or pagination in the semantic module. NBR 10719:2025 is current, but its full appendix/annex clauses have not yet been reviewed; do not claim support for that edition without checking them.
- Every new reusable module uses `tests/examples/<module>/`, containing a `README.md` and standalone `.typ` examples. The examples for supplementary material must cover default standalone use, a 24 pt custom flow, `academic_work`, and `article`; compile them in the artifact suite.

### Public API and validation contracts

- A Typst parameter with a default is named. Required configuration parameters use a `none` sentinel and are validated before use; do not silently treat `none` as valid required data. Optional parameters retain meaningful defaults and validate supplied values.
- Template functions receive `doc` as their first positional argument. Content-block helpers receive content as their first positional argument, conventionally named `it`. Keep deliberate positional APIs such as `cite_in_prose(key)` aligned with the native Typst API; keep configuration named.
- Validate nested dictionaries against explicit required/allowed fields. Reject unknown keys and invalid values with an argument-specific diagnostic. An optional dictionary key with value `none` may be treated as omitted only when the field is genuinely optional.
- Validation helpers return `none` on success. A helper that parses and returns a value must explicitly return that value after validation, so incidental helper results do not leak into Typst's implicit content join.
- Dictionary membership uses `in`; `.has()` is for Typst content introspection, not dictionary keys. Use `.at(key, default: none)` when a dictionary field may be absent.
- Component-local validators return `none`, including when optional collections are omitted. A returned array or dictionary can otherwise be joined into the component's output.
- `capitalize_first_letter_of_content(it)` accepts a string or rich Typst content. It capitalizes the first textual character while preserving nested formatting and link destinations.
- When a component receives a rich record (for example, an advisor or examiner), project the fields it consumes into a narrower record rather than weakening that component's validation allowlist.
- Glossary entries require `key`; `short`, `long`, `plural`, `longplural`, and `description` are optional content; `group` is an optional string; and `custom` is opaque user data. Run `entries` through `prepare_entries_for_glossary(entries: ..., validation_path: ...)` before forwarding them to Glossarium so optional `none` sentinels are omitted. Supply `validation_path` when the entries originate from a collection with a distinct name, such as abbreviations or symbols.
- Validation diagnostics use the shape `Invalid argument <validation_path>: <reason>`. Include a field/index validation path where useful and describe how the caller can correct the value.
- Validation helpers receive the value as `value` and its diagnostic location as `validation_path`; avoid redundant prefixes that merely restate that a parameter is an argument. A reusable adapter should use the same `validation_path` name when it needs to preserve the caller collection name in diagnostics.
- Pass a required `validation_path` positionally when it is part of a low-level helper's required inputs (for example, `require_content(value, validation_path)`). When a higher-level helper gives `validation_path` a default such as `"person"` or `"entries"`, omit it to use the default or override it by name (`validation_path: ...`). Do not pass a defaulted path positionally. Keep this distinction consistent across all call sites.
- Required trailing content blocks remain positional where that is idiomatic Typst composition (for example, `include_appendix(title: [...])[body]`). They are not configuration parameters.

### Language-aware text and titles

- `apply_language_to_content(it, language_tag: ...)` applies Typst language metadata. `format_text_for_foreign_language(it, language_tag: ...)` adds foreign-text emphasis and delegates language tagging to `apply_language_to_content`; its default language is `en-US`. Both take content as their first positional argument, named `it`.
- Use `print_title` for every visible main- and foreign-language title. Pass the full `metadata_of_title` bundle and the full `metadata_of_main_language` bundle. It compares canonical language tags and applies `format_text_for_foreign_language` only when they differ. Do not add a separate foreign-title function or a boolean that duplicates this comparison.
- `content_for_title(metadata_of_title: ...)` returns language-tagged title content for semantic `document(title: ...)` metadata. It does not decide the visible main-versus-foreign treatment. Register semantic document title metadata once from the main-language bundle; do not create a second visible rendering path with native `#title()`.
- The shared abstract component applies the language-aware treatment to foreign-language abstracts. Do not manually wrap translated titles or managed abstracts in `emph`, `text(lang: ...)`, or `format_text_for_foreign_language`.

### PDF bookmarks without layout output

- Register a PDF-only bookmark with `register_pdf_bookmark_for_document(it)` from `src/common/components/heading.typ`. The helper creates a level-one heading with `outlined: false` and `bookmarked: true`, scoped under `show heading.where(outlined: false, bookmarked: true): none`. Typst's PDF exporter collects semantic heading elements for the PDF outline independently of their visible rendering.
- Do not create PDF-only headings with `hide`, `place`, or `box`. `hide` deliberately preserves the hidden content's layout dimensions. A positioned placeholder is unnecessary because the semantic heading can remain at its logical location while its show rule removes its visual output. Keep the bookmark's show rule scoped to the helper so it cannot suppress following visible headings.
- Keep a compiled regression fixture that verifies both PDF bookmark titles and the vertical gap between a visible supplementary heading and its following paragraph.

### Shared typography and footnote flow

- The ABNT profiles establish `base_font_size` as the document-wide baseline (12 pt by default). The common template normalizes text line boxes with `top-edge: 0.8em` and `bottom-edge: -0.2em`; with that 1 em box, simple line spacing is `leading: 0pt`, while 1.5 spacing is `leading: 0.5em`. For a 12 pt base these yield 12 pt and 18 pt baseline intervals. Reusable modules must inherit the active flow and must not assume the ABNT baseline or transport it through state.
- Footnote entries inherit the style of their containing content flow. Establish the flow's text size before page content; use a page break before a new page run with a different size.
- Typst 0.15.1 applies an additional `0.85em` text scale and `0.5em` leading to `footnote.entry`. The `footnotes` module compensates for the text scale before applying the shared `0.916667em` smaller-text factor. Its entry show rule measures the superscript marker, wraps each entry in its own `par` element, and applies a `marker width + 0.1em` hanging indent. The measured return marker links to the call location. `footnote.entry.gap` separates consecutive entries and must remain positive; use its own `gap_between_footnote_entries_by_default` constant rather than tying it to `paragraph_spacing_of_smaller_text`, which is zero under normalized simple spacing. The `spacing: 0pt` belongs to the `par` inside each individual entry and does not replace the entry gap. Retain the 5 cm separator with 1 em clearance. Revisit the compensation and custom link behavior when the pinned compiler changes; the 12 pt, 10 pt, and 24 pt fixtures exercise those flows, and their PDFs must be inspected visually to verify proportional output and links.
- The footnote call marker uses `0.8em` text relative to the active calling flow and a weak `0.2em` gap before the marker. Do not hard-code marker color in the `footnotes` module. The `links` module colors both the call marker and the return marker through `show link`, because the call marker is itself a hyperlink nested in a superscript. Without the links module, both inherit the surrounding text color.
- Running paragraphs set `par.spacing` equal to `par.leading`: academic-work text uses `0.5em` leading/spacing (1.5 baseline interval), while article text uses `0pt` leading/spacing (simple baseline interval). These are separate Typst properties; keep both explicit in `common/style.typ`. Keep block margins distinct from line and paragraph spacing. Block quotations use `auto` external margins so they inherit the active paragraph spacing. Heading block margins use the active paragraph spacing as one complete gap on each side; Typst resolves adjacent block margins using the greater value rather than adding them. Figure titles retain the active body font size but use simple leading/paragraph spacing under NBR 14724:2024 5.1–5.2; sources and legends use smaller, uniform text and simple spacing. Table body cells retain the active body text size and spacing; only their sources and legends are reduced. Compact components may define their own matching leading/spacing pair when their content needs a denser flow. Footnote entry separation uses its own positive constant and must not be tied to zero simple paragraph spacing. Footnote restart at headings is explicitly unsupported; keep explanatory notes continuous through headings and pages. NBR 10520:2023 8.2 recommends restarting explanatory-note numbering by chapter or part, but Quati deliberately does not implement that behavior.
- The `links` and `footnotes` transformations have separate responsibilities and can be declared in either order. `links` uses `show footnote` to color the call marker and `show link` to color the return marker; keep both rules. `footnotes` formats note entries, call-marker size, weak call-marker separation, and hanging alignment. Keep both declaration orders covered by the 12 pt compatibility fixture and the 24 pt reversed-order fixture.

### Text composition and typography conventions

- Keep author-name components separated by one ordinary space. Do not introduce a configurable `name_separator` or double spaces. In title/subtitle output, keep the colon adjacent to the title and retain one following space; place punctuation next to the preceding expression so Typst markup whitespace cannot introduce an unwanted gap.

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
Every reusable module added to `src/` must also have a corresponding
`tests/examples/<module>/` directory containing a short `README.md` and one or
more standalone `.typ` examples. These examples are for manual compilation and
visual inspection unless they are separately registered as artifact fixtures.
They should demonstrate the module's default behavior and meaningful public
configuration options.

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

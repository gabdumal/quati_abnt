# Bibliography module. Módulo de referências

This document describes the bibliography module currently shipped in
`quati-abnt` 0.3.0 and records the remaining scope for its bibliography
redesign.

## Current responsibilities

The module combines three parts of Typst's bibliography pipeline:

1. Typst's native `#bibliography(...)` element loads the user's `.bib` file.
2. Hayagriva interprets BibTeX/BibLaTeX entries and supplies reference data to
   the CSL processor.
3. The package's CSL files format citations and the reference list.

The package supports author–date citations. Numeric citations and numeric
reference-list ordering are not part of the current scope.

## Public API

The module exports one function: `configure(element_title: "Referências")`.
It returns a tuple containing the configured document transformer and the
prose-citation helper:

```typst
#let (apply_bibliography, cite_prose) =
  quati-abnt.bibliography.configure(
    element_title: "Referências",
  )

#show: apply_bibliography

// Place the reference list where it belongs in the document.
#bibliography("references.bib")

A narrative citation: #cite_prose(<source_key>, supplement: [p. 12])
```

`configure` is the only module-level public export. Destructure the returned
values where they are needed; do not call `template` or `cite_prose` as members
of the bibliography module.

### `configure(element_title: "Referências")`

`element_title` is optional and named. It is validated as content and mapped to
Typst's native bibliography `title` argument. The function returns
`(apply_bibliography, cite_prose)`:

- `apply_bibliography(doc)` receives the document content as its first
  positional argument. Use it as a `show` rule to install the package's
  bibliography CSL style and reference-list paragraph formatting.
- `cite_prose(key, supplement: none)` produces a narrative citation. The
  required `key` is one positional Typst label, such as `<source_key>`; strings
  and arrays of labels are not accepted. `supplement` is optional and named,
  and can carry a locator such as a page number.

The document transformer sets the native bibliography style to
`bibliography_style.csl` and formats reference-list paragraphs with
`leading: 0.5em`, `spacing: 1em`, no justification, and no first-line
indentation. These are the current implementation choices, not a claim that
every reference type or field combination has been verified against the
standard.

Parenthetical citations use Typst's native `@source_key` syntax. The module
supplies the CSL style used by those citations through `apply_bibliography`.
Narrative citations use the returned `cite_prose` helper and the separate
`bibliography_style_prose.csl` style.

## Implementation map

| File | Responsibility |
| --- | --- |
| `src/bibliography/lib.typ` | Public export: `configure`. |
| `src/bibliography/main.typ` | Configuration, document transformation, prose-citation helper, and bibliography paragraph formatting. |
| `src/bibliography/bibliography_style.csl` | Parenthetical author–date citations and reference-list formatting. |
| `src/bibliography/bibliography_style_prose.csl` | Prose citation variant; its reference-list section is shared with the main style. |
| `scripts/gen_prose_csl.py` | Rebuilds the prose CSL variant from the main CSL file. This is a maintenance script, not part of the Typst build. |
| `scripts/haya_*.sh` | Hayagriva inspection, input auditing, and sample rendering tools. |

The two CSL files are almost entirely duplicated. Their intended functional
differences are citation-specific: author-name joining and the narrative
placement of the year. Reference-list formatting is intended to remain the
same in both files.

The CSL comments also record how BibLaTeX entry types are mapped by Hayagriva
to CSL types. Preserve this mapping research during the redesign, but treat it
as an implementation investigation rather than proof of standards compliance.

## Current examples and verification coverage

The repository keeps automated API fixtures separate from the standalone
module examples:

- `tests/fixtures/api/prose_citation_label.typ` verifies the default
  `configure()` result and the positional-label `cite_prose` API.
- `tests/fixtures/api/bibliography_configure.typ` verifies a custom
  `element_title`, the returned document transformer, parenthetical citations,
  and a prose citation with a page supplement. `scripts/test.py` compiles both
  API fixtures and checks their PDF text.
- `tests/fixtures/invalid_api/invalid_bibliography_element_title.typ` verifies
  that a non-content, non-string title is rejected with the argument-specific
  diagnostic registered in `scripts/test.py`.
- `tests/modules/bibliography/defaults.typ`,
  `tests/modules/bibliography/element_title.typ`, and
  `tests/modules/bibliography/links_compatibility.typ` are standalone module
  examples intended for manual compilation and visual review. The compatibility
  example configures links before the bibliography transformer, matching the
  order used by the article and academic-work profiles. The artifact runner also
  compiles and inspects all three examples.
- `tests/fixtures/references.bib` currently contains one `@book` entry.
- The article template sample bibliography contains a book and a journal
  article.
- The academic-work sample contains 13 entries: books, online resources, a
  book chapter, conference proceedings paper, and journal articles.
- The footnotes/links and bibliography/links integration examples also use
  Typst's native bibliography element; the latter additionally checks that
  the links module styling is retained by parenthetical and prose citations.
- The artifact suite compiles the automated API fixtures, the standalone
  bibliography module examples, and both complete templates. It does not yet
  contain a dedicated bibliography reference-type matrix or exhaustive
  formatting assertions for every CSL branch.

A successful compilation demonstrates that these examples can be rendered;
it does not establish complete coverage of NBR 6023:2025 or NBR 10520:2023.

## Known limitations to address

1. **The CSL variants duplicate nearly the entire style.** A correction to
   reference formatting must remain synchronized across both files.
2. **The prose-style generator is textual.** It uses exact-match replacements
   and now fails if an expected source fragment is missing or duplicated. It
   builds the complete output before writing, so a failed transformation does
   not partially overwrite the generated file. Whitespace or markup changes
   still require updating the generator; replace this approach with an
   XML-aware transformation during the redesign.
3. **Reference-type coverage is incomplete.** The current sample corpus is not
   sufficient to claim support for every BibLaTeX/Hayagriva type or every
   missing-field combination.
4. **The Hayagriva CLI tools are exploratory.** Their availability and version
   are not part of the pinned Typst toolchain; do not make them required for the
   standard artifact suite without a separate toolchain decision.

## Proposed redesign plan

The remaining bibliography work should proceed from evidence and contracts,
not from a rewrite of the CSL files.

### B1 — Inventory the current output

Capture representative outputs from both profiles and the standalone
prose-citation fixture. Record the current citation text, reference text,
ordering, punctuation, typographic emphasis, links, and page behavior. Keep the
current PDFs as temporary comparison artifacts, not as unquestioned compliant
baselines.

### B2 — Define the input and reference-type matrix

Create one `.bib` fixture corpus with explicit expected output for each
supported entry type. Begin with the types already present in the samples, then
investigate books, chapters, journal articles, conference papers, theses and
dissertations, legislation, online resources, technical reports, software,
and datasets where the Hayagriva model supports them.

Include missing and combined fields: author/editor, publication place,
publisher, date, issue, volume, page range, DOI, URL, and access date. Include
organizational authors, multiple authors, same-author/same-year works,
capitalization, language-sensitive titles, and DOI/URL combinations. For every
case, record the source entry, Hayagriva interpretation, CSL branch, expected
citation, and expected reference-list entry.

### B3 — Settle the module API

**Completed:** the module now exposes one `configure(element_title: ...)`
function. It returns `(apply_bibliography, cite_prose)`, keeping the document
show-rule transformation and prose-citation helper together without exposing
multiple module-level functions. The native `#bibliography("references.bib")`
element remains the user's entry point for the reference list.

### B4 — Simplify and make CSL maintenance reproducible

Choose one maintainable source of truth for the two citation variants. Evaluate
an XML-aware generator that changes only citation-specific nodes while keeping
bibliography formatting identical. Add a deterministic regeneration workflow
and a clear review diff. Do not use raw string replacement as the long-term
source-generation mechanism.

### B5 — Verify the rendered behavior

Add standalone bibliography examples and inspect their generated PDFs. Check
citation forms, reference ordering, punctuation, capitalization, italics and
bold, hanging/paragraph layout, DOI and URL text, clickable destinations, and
same-author/same-year disambiguation. Run the examples outside both ABNT
profiles as well as inside the article and academic-work templates.

### B6 — Document the supported scope

Publish only the reference types and field combinations represented in the
verified matrix. Document unsupported or lossy BibLaTeX/Hayagriva mappings
explicitly. Map output requirements to the applicable clauses of NBR 6023:2025
and NBR 10520:2023, distinguishing normative requirements from institutional
conventions and project choices.

## Design references

The earlier scope, exclusions, and fixture-matrix proposal are preserved in
[`design_0_3_0.md`, section 8](../design_0_3_0.md#8-bibliography-scope-and-future-redesign)
and the former M6 plan. This page is the current working brief for the
bibliography redesign; the 0.3.0 document is historical context.

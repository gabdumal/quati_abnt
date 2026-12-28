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

The package supports author–date citations, in parenthetical and prose forms.
Numeric citations and numeric reference-list ordering are not part of the
current scope. For in-text citations with four or more authors, the project
uses the first author followed by *et al.* in both parenthetical and prose
forms. The reference list always displays every author, regardless of author
count.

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
| `scripts/gen_prose_csl.py` | Deterministically rebuilds the prose CSL variant from the canonical style, validates the XML structure, and preserves the bibliography subtree byte-for-byte. |
| `tests/test_gen_prose_csl.py` | Unit tests for transformation invariants, citation-only *et al.* abbreviation, complete reference author lists, citation disambiguation configuration, and generator CLI behavior. |
| `scripts/haya_inspect.sh` | Prints the parsed YAML for one BibLaTeX entry using Hayagriva's CLI. |
| `scripts/haya_audit.sh` | Runs lightweight source heuristics and checks Hayagriva's parsed dates and entry-type mappings. |
| `scripts/haya_render.sh` | Renders citations or bibliography entries through Hayagriva's CLI using either CSL file. |

The two CSL files remain separate because Typst/Hayagriva's CSL integration
uses one citation layout per style. The canonical `bibliography_style.csl`
defines parenthetical citations; the generated `bibliography_style_prose.csl`
changes only citation presentation and identifying metadata. The complete
`<bibliography>` element is copied byte-for-byte, so reference-list behavior
has one source of truth.

Generate the prose style after editing the canonical CSL:

```bash
python3 scripts/gen_prose_csl.py
python3 scripts/gen_prose_csl.py --check
python3 scripts/gen_prose_csl.py --watch
```

Do not edit `bibliography_style_prose.csl` manually. The `--check` command is
also part of `scripts/test.py`; it fails when the generated file is missing or
stale. The generator validates its expected CSL structure before editing and
writes the output atomically.

The CSL comments also record how BibLaTeX entry types are mapped by Hayagriva
to CSL types. Preserve this mapping research during the redesign, but treat it
as an implementation investigation rather than proof of standards compliance.
The `haya_*.sh` scripts use the Hayagriva CLI itself to inspect the parsed
intermediate representation and rendered output; they do not introduce a
second parser or renderer.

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
  `tests/modules/bibliography/element_title.typ`,
  `tests/modules/bibliography/links_compatibility.typ`, and
  `tests/modules/bibliography/citation_author_rules.typ` are standalone module
  examples intended for manual compilation and visual review. The compatibility
  example configures links before the bibliography transformer, matching the
  order used by the article and academic-work profiles. The author-rules example
  demonstrates the intended three-author, four-author, same-surname, and
  same-author/same-year behavior. It is intentionally excluded from automated
  PDF assertions for same-surname output because of the pinned Hayagriva 0.10.1
  defect described below.
- `tests/fixtures/references.bib` currently contains one `@book` entry.
- The article template sample bibliography contains a book and a journal
  article.
- The academic-work sample contains 13 entries: books, online resources, a
  book chapter, conference proceedings paper, and journal articles.
- The footnotes/links and bibliography/links integration examples also use
  Typst's native bibliography element; the latter additionally checks that
  the links module styling is retained by parenthetical and prose citations.
- The artifact suite compiles the automated API fixtures, the regular
  bibliography module examples (excluding the manual `citation_author_rules.typ`
  diagnostic example), and both complete templates. It does not yet
  contain a dedicated bibliography reference-type matrix or exhaustive
  formatting assertions for every CSL branch.

A successful compilation demonstrates that these examples can be rendered;
it does not establish complete coverage of NBR 6023:2025 or NBR 10520:2023.

## Known limitations to address

1. **Reference-type coverage is incomplete.** The current sample corpus is not
   sufficient to claim support for every BibLaTeX/Hayagriva type or every
   missing-field combination.
2. **Known author-disambiguation defect in the pinned processor.** Typst 0.15.1
   embeds Hayagriva 0.10.1. In this version, when different works have first
   authors with the same surname and publication year, citation-side name
   disambiguation can leak its author-suppression state into bibliography
   rendering. With the package's four-author *et al.* citation rule, the
   corresponding reference entry can be truncated even though the bibliography
   macro requests all authors. This violates the package's all-author reference
   policy and NBR 6023:2025. The fix is merged upstream in
   [Hayagriva PR #535](https://github.com/typst/hayagriva/pull/535), but is not
   present in 0.10.1. No reliable CSL-only workaround is known that preserves
   both initials-on-demand disambiguation and complete reference author lists.
   Keep the intended CSL rules and document/flag affected outputs; do not claim
   those cases are compliant.
3. **Hayagriva CLI tools are the investigation workflow.** Use
   `haya_inspect.sh`, `haya_audit.sh`, and `haya_render.sh` to inspect parsed
   BibLaTeX data, mapping behavior, citations, and references through the
   pinned default processor. They are diagnostic tools, not a compliance
   validator or substitute for final Typst integration checks.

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

**Completed:** `bibliography_style.csl` is the canonical source. The XML-aware
`gen_prose_csl.py` generator changes only citation-specific nodes and style
metadata, preserves the bibliography subtree byte-for-byte, supports one-shot,
check, and watch modes, and has a dedicated Python unit suite.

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

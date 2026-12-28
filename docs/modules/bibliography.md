# Bibliography module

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
forms; the term is italicized. The bibliography CSL is configured to display
every author, regardless of author count. The pinned Hayagriva version has a
known rendering defect that can violate this policy for same-surname/same-year
records, described below.

There is a known exception caused by Hayagriva 0.10.1: when two cited items
share the same first-author surname and publication year, given-name
disambiguation can leak into bibliography rendering and truncate the author
list to the first author followed by *et al.*. This is tracked in
[Hayagriva issue #470](https://github.com/typst/hayagriva/issues/470). The
bibliography CSL contains no truncation threshold; its `<et-al>` element only
styles the term if the processor emits it. Removing that element would hide the
abbreviation but would not restore the omitted authors. There is no reliable
CSL-only workaround while keeping the required citation disambiguation and the
pinned Typst 0.15.1 / Hayagriva 0.10.1 toolchain. The diagnostic example keeps
this case visible; its affected reference entries are known not to comply until
the processor defect is fixed upstream or the rendering engine is upgraded.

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

An authorless prose citation: #cite_prose(<source_key>, authorless_title: [Title], supplement: [p. 7])
```

`configure` is the only module-level public export. Destructure the returned
values where they are needed; do not call `template` or `cite_prose` as members
of the bibliography module.

### `configure(element_title: "Referências")`

`element_title` is optional and named. It is validated as content and mapped to
Typst's native bibliography `title` argument. The function returns
`(apply_bibliography, cite_prose)`:

- `apply_bibliography(doc)` receives document content as its first positional
  argument. Use it as a `show` rule to install the package's bibliography CSL
  style and reference-list paragraph formatting.
- `cite_prose(key, supplement: none, authorless_title: none)` produces a
  narrative citation. `key` must be one Typst label, supplied directly as a
  native label literal such as `<brasil:1995:plano_diretor_reforma>`; strings
  and arrays of labels are not accepted. `supplement` is optional and named,
  and can carry a locator such as a page number. `authorless_title` is optional
  content for an unauthored work; it is placed before the parenthesized date
  because Hayagriva 0.10.1 suppresses the CSL title substitute when rendering
  `form: "prose"`.

The authorless-title behavior is a known Hayagriva 0.10.1 limitation, tracked in
[Hayagriva issue #536](https://github.com/typst/hayagriva/issues/536). In its
prose-citation path, Hayagriva requests only the author variable. This bypasses
the CSL `<substitute>` branch, so an item without an author loses its title
substitute and the citation can collapse to only `(year, locator)`. The issue's
maintainer response says that this cannot be repaired cleanly through the CSL
style and that the title must be supplied manually. The package's
`authorless_title` parameter is that explicit workaround.

The CSL expression remains the interoperable one:

```xml
<substitute>
  <names variable="editor" />
  <text variable="title" form="short" />
</substitute>
```

`title` with `form="short"` is the CSL-standard way to request the short form
of a title; `title-short` is deprecated. Zotero maps this short form to its
**Short Title** field, and Hayagriva maps BibLaTeX `shorttitle` to the same
short-title data. For ABNT, populate that field with the exact title form
required for the citation (for example, `Inglês`, `Anteprojeto [...]`, or
`A flor [...]`), rather than an arbitrary shortened title. This lets a Zotero
library and a BibLaTeX fixture express the same CSL intent. The manual
`authorless_title` value in prose calls should match the short title stored in
the bibliography record.

The document transformer sets `bibliography_style.csl` and formats
reference-list paragraphs with `leading: 0.5em`, `spacing: 1em`, no
justification, and no first-line indentation. These are current implementation
choices, not a claim that every reference type or field combination has been
verified against the standard.

Parenthetical citations use Typst's native citation function with a label,
for example `#cite(<brasil:1995:plano_diretor_reforma>)`. Narrative citations
use the returned `cite_prose` helper and the generated
`bibliography_style_prose.csl` style. Typst label literals support colons and
Unicode directly.

The document's text language controls localized CSL terms. For Portuguese
ABNT output, standalone documents should set
`#set text(lang: "pt", region: "BR")`; the article and academic-work
templates obtain this from their document metadata.

## Implementation map

| File | Responsibility |
| --- | --- |
| `src/bibliography/lib.typ` | Public export: `configure`. |
| `src/bibliography/main.typ` | Configuration, document transformation, prose-citation helper, and bibliography paragraph formatting. |
| `src/bibliography/bibliography_style.csl` | Canonical parenthetical author–date citations and provisional reference-list output. |
| `src/bibliography/bibliography_style_prose.csl` | Generated prose-citation variant; its bibliography element is copied from the canonical style. |
| `scripts/gen_prose_csl.py` | Generates the prose variant, validates the canonical citation structure, and writes the result atomically. |
| `tests/test_gen_prose_csl.py` | Unit tests for the transformation, author-count rules, disambiguation settings, bibliography preservation, and generator CLI. |
| `scripts/haya_inspect.sh` | Prints the parsed YAML for one BibLaTeX entry using Hayagriva's CLI. |
| `scripts/haya_audit.sh` | Runs lightweight source heuristics and checks Hayagriva's parsed dates and entry-type mappings. |
| `scripts/haya_render.sh` | Renders citations or bibliography entries through Hayagriva's CLI using either CSL file. |

The two CSL files remain separate because Typst/Hayagriva uses one citation
layout per style. The canonical `bibliography_style.csl` defines parenthetical
citations; the generated `bibliography_style_prose.csl` changes citation
presentation and identifying metadata. The `<bibliography>` element is copied
as an unchanged XML subtree, giving reference formatting one source of truth.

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

The `haya_*.sh` scripts use Hayagriva's own CLI to inspect parsed BibLaTeX data
and rendered output. Preserve mapping observations from those investigations
as implementation notes; they are diagnostic evidence, not proof of standards
compliance.

`cite_prose` uses the generated prose CSL style. The document's text language
must match the intended localized citation terms; for Portuguese ABNT output,
use `#set text(lang: "pt", region: "BR")` (the complete templates derive this
from document metadata).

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
  `tests/modules/bibliography/links_compatibility.typ`,
  `tests/modules/bibliography/citation_author_rules.typ`, and
  `tests/modules/bibliography/citation_rules.typ` are standalone module examples
  intended for manual compilation and visual review. The compatibility example
  configures links before the bibliography transformer, matching the order used
  by the article and academic-work profiles. `citation_author_rules.typ` is a
  focused diagnostic for author-count and name-disambiguation behavior.
  `citation_rules.typ` is the new author-date citation matrix for NBR 10520:2023
  §6.1. It exercises personal and institutional authors, government authors,
  title-based citations without authors, locators, four-or-more-author citations
  with italicized *et al.*, parenthetical and prose forms, same-surname
  disambiguation, same-author/year
  suffixes, grouped years, and groups of different authors. It uses the companion
  `tests/fixtures/bibliography/citation_rules.bib`. These examples are manual
  review artifacts and are not yet part of automated PDF assertions.
- `tests/fixtures/references.bib` currently contains one `@book` entry.
- The article template sample bibliography contains a book and a journal
  article.
- The academic-work sample contains 13 entries: books, online resources, a
  book chapter, conference proceedings paper, and journal articles.
- The footnotes/links and bibliography/links integration examples also use
  Typst's native bibliography element; the latter additionally checks that
  the links module styling is retained by parenthetical and prose citations.
- The artifact suite compiles the automated API fixtures, the registered
  bibliography module examples, and both complete templates. The manual
  `citation_author_rules.typ` and `citation_rules.typ` examples are deliberately
  not registered for PDF compilation while their citation output is under review.
  The suite does not yet contain a bibliography reference-type matrix or
  exhaustive formatting assertions for every CSL branch.

The new `citation_rules` example is a citation-rule exercise, not a reference-list
formatting test. Its BibLaTeX fixture contains the author/date/title-short data
needed to reproduce the standard's in-text examples. Where NBR 10520:2023 gives
only an in-text citation and no complete bibliographic record, unrelated
reference metadata is intentionally omitted. Reference-list formatting will be
rebuilt and tested separately against NBR 6023:2025. A successful compilation
demonstrates that the examples can be rendered; it does not establish complete
coverage of either standard.

## Current redesign boundary

The canonical `bibliography_style.csl` has been restarted as a small author-date
style without the former macro layer. The first implementation step focuses on
in-text citations from NBR 10520:2023 §6.1. Its reference-list section is only a
temporary minimal output structure required by the native Typst bibliography
pipeline; it is not yet intended to satisfy NBR 6023:2025. Reference formatting
will be built incrementally after the citation calls are reviewed. The current
manual fixture is the working checklist for that first citation milestone.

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
   layout requests all authors. This violates the package's all-author reference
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
4. **Prose conjunction depends on document language.** The CSL locale defines
   the Portuguese conjunction `e`. Hayagriva selects localized terms using the
   document's active text language. Standalone Portuguese examples must set
   `#set text(lang: "pt", region: "BR")`; the complete article and academic-work
   templates obtain this setting from document metadata. Do not replace `and`
   with a global regex show rule: that could corrupt words inside author or
   institutional names. Documents configured in English may legitimately
   receive the English conjunction.
5. **Authorless prose citations.** Hayagriva's `form: "prose"` implementation
   extracts the author field and suppresses that part when rendering the date
   parenthetically. For entries without an author, a CSL title substitute inside
   `<names variable="author">` is therefore suppressed too, leaving only the
   date/locator. Supply the title explicitly through `authorless_title: [Title]`,
   for example `#cite_prose(<ingles:2012:guia_conversacao>, authorless_title:
   [Inglês], supplement: [p. 7])`. NBR 10520:2023 §6.1.1.4 illustrates the
   title-led parenthetical form; this helper parameter is the package's explicit
   integration for including the title in a prose sentence.

### Other reference-list issues observed in the current citation matrix

These are outside the current author-date citation correction and must be
resolved during the NBR 6023:2025 reference-list redesign:

- **Anonymous title capitalization:** the current CSL uppercases the complete
title. NBR 6023:2025 §6.7 calls for uppercase on the first word of a title-led
entry (including an initial article or monosyllable), not necessarily the
entire title.
- **Alphabetical ordering of title-led entries:** the current bibliography
sort keys are author, issued date, and title. Because records without authors
all lack the first key, their dates can order them before their titles. The
current sample output demonstrates chronological rather than alphabetical
ordering. This requires a deliberate no-author sorting strategy.
- **Incomplete reference types and optional fields:** the citation fixture
contains intentionally incomplete reference metadata. The current style does
not yet verify article/container titles, volume, issue, page range, publication
month, DOI, URL, access date, or all publisher/place combinations. Do not treat
those outputs as complete NBR 6023 references.
- **Reference title emphasis:** bold is the project's selected convention for
authored titles, but the bibliography structure remains provisional until each
reference type is verified. Title-led entries follow the special §6.7 rule
above.

## Proposed redesign plan

The remaining bibliography work should proceed from the standards' examples,
parsed Hayagriva data, and explicit expected outputs.

### B1 — Inventory the current output

Capture representative outputs from both profiles and the standalone
prose-citation fixture. Record the current citation text, reference text,
ordering, punctuation, typographic emphasis, links, and page behavior. Keep the
current PDFs as temporary comparison artifacts, not as unquestioned compliant
baselines.

### B2 — Define the input and reference-type matrix

Use NBR 6023:2025 §7 (*Reference models*) as the complete inventory of
reference types and §8 (*Transcription of elements*) as the cross-cutting
rules for constructing them. Add a fixture for every model and every normative
example in those sections; record its clause/example number and printed page.
Do not limit the matrix to the reference types already present in the starter
`.bib` files.

For every case, record the source metadata, Hayagriva interpretation, CSL
branch, and expected rendered reference. Include the standard's variations
for personal and corporate responsibility, titles, editions, publication
data, physical descriptions, series, notes, identifiers, online resources,
missing elements, and other conditional data. Add combined and absent-field
cases where the standard permits them, including DOI/URL and access-date
combinations. Mark a case unsupported when the Hayagriva data model cannot
represent it; do not silently omit it or claim conformance.

### B3 — Settle the module API

**Completed:** the module now exposes one `configure(element_title: ...)`
function. It returns `(apply_bibliography, cite_prose)`, keeping the document
show-rule transformation and prose-citation helper together without exposing
multiple module-level functions. The native `#bibliography("references.bib")`
element remains the user's entry point for the reference list.

### B4 — Rebuild the CSL incrementally

**In progress:** the old macro-heavy style has been replaced with a small
author-date baseline. `bibliography_style.csl` is the canonical source and
`gen_prose_csl.py` generates the prose-citation variant. The first manual
example covers the author-date citation rules in NBR 10520:2023 §6.1. The
reference-list section remains provisional; reference formatting will be
implemented separately, one reference type and optional-field combination at a
time.

### B5 — Verify the rendered behavior

**In progress:** manually compile `tests/modules/bibliography/citation_rules.typ`
and use the Hayagriva CLI helpers to compare parsed input and rendered
citations. The next phase will create reference-list examples, then check
ordering, punctuation, capitalization, emphasis, optional fields, DOI/URL
output, links, and paragraph layout through the CLI and Typst.

### B6 — Document the supported scope

Publish only the reference types and field combinations represented in the
verified matrix. Document unsupported or lossy BibLaTeX/Hayagriva mappings
explicitly. Map output requirements to the applicable clauses of NBR 6023:2025
and NBR 10520:2023, distinguishing normative requirements from institutional
conventions and project choices.

## Project context

The package architecture, standards hierarchy, and current support boundaries
are summarized in [`docs/project.md`](../project.md). This page is the detailed
working brief for bibliography implementation and verification.

### Reference-list typographic emphasis

The style selects bold for the title element in authored references. ABNT NBR
6023:2025, 6.7 permits bold, italics, or underlining, provided the selected
resource is uniform; bold is this project's choice, not an exclusive ABNT
requirement. For works without an identified author, §6.7 requires the first word of the
entry title (including an initial article or monosyllable, where applicable) to
be uppercase; it does not call for the entire title to be uppercased. The
current CSL's whole-title uppercase transform is a known provisional mismatch.

The reference names configuration does not abbreviate author lists. A CSL
`et-al` formatting child is present only to render the term in italics if the
pinned Hayagriva 0.10.1 processor incorrectly emits it through its known
disambiguation state leak. Such an output is still considered incomplete and
non-compliant with this project's all-author reference policy.

### BibLaTeX citation-key convention

Project BibLaTeX entries use descriptive keys in the form
`first_author_surname:year:descriptive_words`, for example
`brasil:1995:plano_diretor_reforma`. Personal authors use the first author's
surname; corporate authors use a normalized institution name; works without
an identified author use a distinctive title word in the first segment. The final segment
is a concise, lowercase snake-case description that distinguishes works by the
same author in the same year.

Typst source files use native label literals directly, such as
`#cite(<brasil:1995:plano_diretor_reforma>)` and
`#cite_prose(<brasil:1995:plano_diretor_reforma>)`. Colons and Unicode are
supported directly in label literals.

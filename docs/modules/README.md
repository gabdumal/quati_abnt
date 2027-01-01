# Reusable modules

Feature modules can be used without the `article` or `academic_work` profile.
Each `configure()` call returns an immutable configuration. Apply document
transformations through `.apply`; call reusable functions through
`.components`.

## Module overview

| Module | Main API | Scope and normative basis |
| --- | --- | --- |
| `bibliography` | `.apply`, `.components.cite_in_prose` | Author–date citations and reference lists. NBR 10520:2023 §6.1; NBR 6023:2025 §6. |
| `footnotes` | `.apply` | Native explanatory footnotes, formatted under NBR 14724:2024 §5.2.1 and NBR 10520:2023 §8. |
| `quotes` | `.apply` | Native inline quotes and formatted block quotes. NBR 10520:2023 §§7.1–7.1.1. |
| `links` | `.apply` | Hyperlink, citation, cross-reference, and footnote-marker colors. The default accent color is a project choice, not the black-text recommendation in NBR 14724:2024 §5.1. |
| `editorial_notes` | `.components` | Collaboration annotations only; not an ABNT document element. |
| `supplementary_material` | `include_appendix`, `include_annex` | Semantic appendix and annex headings. NBR 14724:2024 §§4.2.3.3–4; NBR 15287:2025 §§4.2.3.3–4; NBR 6022:2018 §§5.3.3–4. |
| `common` | `.components` | Shared figures, tables, equations, titles, language helpers, glossary and terms. Relevant clauses are listed below. |

## Configure a module

Document-transforming modules return an `apply` function:

```typst
#let quotes = quati-abnt.quotes.configure()
#show: quotes.apply

#let footnotes = quati-abnt.footnotes.configure()
#show: footnotes.apply
```

Modules with callable helpers expose them under `.components`:

```typst
#let bibliography = quati-abnt.bibliography.configure(
  title: "Referências",
)
#show: bibliography.apply
#let cite_in_prose = bibliography.components.cite_in_prose

#cite(<source_key>)
#cite_in_prose(<source_key>, supplement: "p. 12")
#bibliography("references.bib")
```

`cite_in_prose` takes one Typst label positionally. Its optional named
arguments are `supplement` and `title_of_authorless_citation`. Supply the
latter when a narrative citation has no author; Hayagriva 0.10.1 may bypass
the CSL title substitute for that path.

## Formatting decisions

### References and citations

NBR 6023:2025 §6.3 requires left-aligned, single-spaced references separated
by one blank single-spaced line. The templates use the shared
`spacing_equal_to_empty_line: 1em` for that gap. The bibliography module does
not set paragraph rhythm when used alone; it inherits the document context.

NBR 10520:2023 §6.1 governs the author–date citation path. Numeric citations
and numeric reference ordering are not implemented. Hayagriva 0.10.1 can
truncate author lists when works share a first-author surname and year; CSL
cannot reliably correct this.

### Footnotes

NBR 14724:2024 §5.2.1 supplies the 5 cm separator and simple spacing for
footnotes. Article-author curricula follow NBR 6022:2018 §5.1.2: Quati uses
asterisks indexed by the authors array and offsets subsequent native
explanatory-footnote numbers by `metadata.authors.len()`. No auxiliary state
or native footnote-counter reset is used.

Explanatory notes remain continuously numbered. NBR 10520:2023 §8.2
recommends restarting them by chapter or part; Quati intentionally does not
implement that behavior. Typst 0.15.1 applies an intrinsic `0.85em` scale to
footnote entries, which the module compensates for.

### Block quotations

NBR 10520:2023 §7.1.1 calls for quotations longer than three lines to use
smaller type, simple spacing, no quotation marks, and a recommended 4 cm
left indent. Quati uses the shared smaller-text scale as its size convention.
Use `#quote(block: true)[...]` to request the block treatment; the module does
not infer line count.

### Appendices and annexes

The supplementary-material module owns independent uppercase-letter
sequences. Set `lettered: false` for the single-item form allowed by
NBR 6029:2023 §§4.2.3.4–4.2.3.5. The active profile supplies heading
typography and alignment; the semantic module does not duplicate those rules.

## Shared components

Configured profiles expose `illustration`, `breakable`, and
`source_for_author_created_content` through `profile.components`.

`illustration(body, width: ..., source: auto, note: none)` adds an optional
source and notes to a native figure. `width` is required and shared by the
caption, figure content, and footer. The original `FigureElem` is preserved so
its counter, label, references, and outline entry remain intact. The component
controls ABNT presentation only; it does not control pagination or placement.

The configured helper resolves `source: auto` using document metadata and
appends the publication year. Use `source: none` to omit the source line (although the standard normally
requires source identification), or pass content to provide an explicit
source. Notes remain independent. The
low-level component in `src/common/components/illustration.typ` can also be
imported directly; without a configured profile, its automatic source omits
the year.

`breakable(body)` scopes two Typst rules to its content: principal figures can
break across pages, and captions above figures stay with the first fragment.
Use it for long tables, text, or multiline code. The content itself must have
natural page-break opportunities; a single image cannot be split. The
illustration source and notes follow the final fragment and may continue onto
a later page.

To float the complete composition, wrap `illustration()` in
`place(..., float: true)`. This moves its caption, content, source, and notes
together. Do not combine `place` and `breakable` for the same illustration.
The common template sets `place.clearance` to the active profile's paragraph
spacing.

| Component | Decision | Normative basis |
| --- | --- | --- |
| `abstract` | One concise paragraph; keywords below, separated by semicolons and ending in a period. Quati inserts a `1em` gap before keywords. | NBR 6028:2021 §§4.1.2, 4.1.7; NBR 14724:2024 §§4.2.1.7–4.2.1.8. |
| `heading` | Numbered hierarchy, aligned continuation lines, centered unnumbered titles. Profile-specific size and margin details are project conventions. | NBR 6024:2012 §4.1; NBR 14724:2024 §§5.2.2–5.2.3; NBR 6027:2012 §6.1. |
| `illustration` | Requires an explicit `width`; wraps the original native `figure` and its footer in a width-constrained block, avoiding duplicate counter/outline entries and width-style leakage into nested blocks. It applies ABNT presentation only; it does not control pagination or placement. | NBR 14724:2024 §§5.2 and 5.8. |
| `breakable` | Scopes native Typst rules to make principal figures breakable and top captions sticky. Use for long tables, text, and multiline code; content still needs natural page-break opportunities. | Typst pagination behavior; supports NBR 14724:2024 illustration presentation. |
| `table` | Native table content with horizontal-rule formatting; column alignment remains author-defined. | NBR 14724:2024 §5.9; IBGE 1993 §§4.3–4.4. |
| `equation` | Separate font settings for native equations and the custom component. `(1.1)` is a project numbering default. | NBR 14724:2024 §5.7. |
| `simple_pre_textual_list` | Abbreviations alphabetically; symbols in first-use order; two aligned columns without a separator. | NBR 14724:2024 §§4.2.1.11–4.2.1.12. |
| `list_of_outlines` | Figure and table entries use their designation, number, em dash, title, and page. All three lists share the outline-entry hyperlink wrapper. Figure and table lists retain Typst's `indented()` compositor; the contents list uses a two-column grid with a fixed first column measured from the widest styled section indicator and preserves the heading hierarchy. Page inclusion mirrors Typst 0.15.1's figure-outline rule (`outlined` and either a caption or numbering). | NBR 14724:2024 §§4.2.1.9–4.2.1.10; NBR 6027:2012 §5.2. |
| `glossary` | Alphabetical terms; Quati separates each term from its definition with a period (the norm's example uses a colon). | NBR 14724:2024 §4.2.3.2. |

The glossary adapter passes Glossarium's native fields through unchanged.
Register entries before `@key` references and print each collection at least
once. Lists that provide their own visible layout may call
`print-glossary(entries, invisible: true)` to register reference targets
without displaying Glossarium's layout.

For tables, bold header cells and exact rule weights are project conventions.
The IBGE rules guide horizontal and internal vertical separators; the
formatter does not generate table titles, sources, units, notes, or
data-specific column alignment.

# Project guide

## Scope and architecture

`quati-abnt` provides two configured document profiles:

- `article`, based on ABNT NBR 6022.
- `academic_work`, based on ABNT NBR 14724.

Each profile's `configure(metadata: metadata_of_document, ...)` validates the
complete metadata object once and returns `apply` plus configured components.
The academic-work profile also returns page functions. The common template
owns shared typography and metadata-bound components; profile modules own
profile-specific layout and pagination. Standalone feature modules expose
their own `.apply` or `.components` API and do not apply a complete profile.

The package implements selected presentation rules. It is not an ABNT
compliance checker, and journal or institutional requirements may differ.

## Decision policy

Use the applicable ABNT standard and its current corrections first. Consult
the UFJF CDC manual only to resolve an ambiguity, never to override an explicit
ABNT rule. Where the standard permits a choice or gives no exact visual value,
document the choice as a Quati convention. This map uses NBR 14724:2024
(version corrected in 2025) and NBR 6023:2025.

## Standards-to-implementation map

| Topic | Normative basis | Quati implementation |
| --- | --- | --- |
| Article opening | NBR 6022:2018 §§5.1.1–5.1.3 | Main title, optional translated title, authors, and concise author curricula. Author notes use a separate asterisk sequence derived from the authors array; native explanatory notes continue after that count. Applying level-one heading typography to the ordinary-text title is a project choice. |
| Academic-work structure | NBR 14724:2024 §§4.1–4.2.3 | Separate external, pre-textual, textual, and post-textual content. Metadata supplies the cover, title page, cataloging data, approval page, and optional elements. Each advisor record declares `is_co_advisor`; list position does not define the role. |
| Page format and text | NBR 14724:2024 §§5.1–5.3 | A4, 3 cm top/inner and 2 cm bottom/outer margins; mirrored margins for duplex output. The default text size is 12 pt, defined once; related type sizes and spacing use `em`. Pre-textual pages are counted but not numbered; the cataloging-data verso is excluded from the logical count. |
| Paragraph rhythm | NBR 14724:2024 §5.2; NBR 6022:2018 §6.1 | Academic work defaults to 1.5 line rhythm; article body text uses simple spacing as an editorial choice. Leading and paragraph spacing remain separate settings. |
| Headings and contents | NBR 14724:2024 §§5.2.2–5.2.3; NBR 6024:2012 §4.1; NBR 6027:2012 §6.1 | Numbered headings use a consistent hierarchy and aligned continuation lines; unnumbered titles are centered. Heading margins use the heading's own font size: factor `1` in articles and `1.5` in academic work. `heading_emphasis` selects uppercase or larger text; the internal scale is `1` or `1.083333`. Exact level styling and margin factors are project conventions. |
| Abstracts | NBR 14724:2024 §§4.2.1.7–4.2.1.8; NBR 6028:2021 §§4.1.2, 4.1.7–4.1.8 | One concise paragraph without topic enumeration; keywords follow below, separated by semicolons and ending in a period. Quati uses a `1em` gap before the keyword paragraph. Recommended word ranges are not enforced. |
| Citations and quotations | NBR 10520:2023 §§6.1, 7.1.1, 8.2 | Author–date citations; direct quotations longer than three lines use smaller type, simple spacing, no quotation marks, and the recommended 4 cm indent. Explanatory footnotes use continuous numbering; unlike the recommendation in §8.2, numbering is not restarted by chapter or part. |
| References | NBR 6023:2025 §§6.1–6.7 and 7–8; NBR 14724:2024 §5.2 | Typst profiles control left alignment, simple line spacing, and the blank line between entries; `spacing_equal_to_empty_line` is currently `1em`. CSL controls each reference's elements, order, punctuation, and emphasis. Quati renders each user-supplied element that is permitted by that document model; optional elements are handled per entry, without collection-wide validation under §6.8. See [`bibliography.md`](bibliography.md) for the normative matrix and BibLaTeX → Hayagriva → CSL limitations. |
| Illustrations | NBR 14724:2024 §§5.2 and 5.8 | `illustration(width: ...)` adds the source and notes to the original native figure and gives the caption, content, and footer one shared width. It preserves the counter, label, references, and outline entry; it does not control pagination or placement. `breakable(body)` opts principal figures into page breaks and keeps top captions with the first fragment. Use it for long tables, text, and multiline code whose content has natural break opportunities. Wrap `illustration()` in `place(..., float: true)` to float the complete composition. Do not combine floating with multi-page pagination. Quati's simple-text spacing between components is a project convention; the standard requires simple line spacing and alignment with the illustration margins. |
| Tables | NBR 14724:2024 §5.9; IBGE, *Normas de apresentação tabular* (1993) §§4.3–4.4 | Table construction remains native Typst. The formatter applies horizontal-rule conventions, avoids outer vertical rules, and leaves column alignment to the data. Bold headers and exact rule weights are project choices. |
| Pre-textual lists and glossary | NBR 14724:2024 §§4.2.1.9–4.2.1.13 and §4.2.3.2 | Figure and table lists show the designator, number, em dash, title, and page. All three lists share the outline-entry hyperlink wrapper; figure and table lists retain Typst's `indented()` compositor, while the contents list uses a two-column grid with a fixed first column measured from the widest styled section indicator. Page inclusion for figure and table lists mirrors Typst 0.15.1's figure-outline rule (`outlined` and either a caption or numbering) using the same figure-kind selectors as each list. Abbreviations are alphabetized; symbols follow first appearance. Their rows use two aligned columns without a separator. The combined abbreviations-and-acronyms list is a project choice; the standard recommends separate lists. Glossary entries are alphabetical. |
| Appendices and annexes | NBR 14724:2024 §§4.2.3.3–4.2.3.4; NBR 15287:2025 §§4.2.3.3–4.2.3.4; NBR 6022:2018 §§5.3.3–5.3.4; NBR 6029:2023 §§4.2.3.4–4.2.3.5 | The supplementary-material module provides independent letter sequences and delegates typography to the active profile. `lettered: false` supports the single-item form. |
| Equations | NBR 14724:2024 §5.7 | Native equations and the custom `equation` component have separate font-family settings. The `(1.1)` numbering pattern is a template default, not a prescribed ABNT pattern. |

## Known limits

Numeric citations and numeric reference ordering are not implemented. Footnote
numbering does not restart by chapter or part. There is no dedicated report,
research-project, spine, or index template. The table and bibliography
rendering still require visual review against the applicable standard and
institutional manual.

The package intentionally does not redistribute ABNT standards. Check the
current edition and corrections before relying on a clause.

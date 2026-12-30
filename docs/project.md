# Project guide

## Purpose and architecture

`quati-abnt` is a Typst package with two document templates and reusable
feature modules.

| Layer | Contents |
| --- | --- |
| Templates | `article` and `academic_work` |
| Shared components | Typography, headings, figures, tables, equations, and glossary |
| Reusable modules | Supplementary material, bibliography, footnotes, quotes, links, and editorial notes |

Templates compose the shared components and feature modules. Feature modules
can also be used in other Typst documents, but they do not apply either
complete document profile or make the surrounding document ABNT-compliant.
The bibliography module currently supports author–date citations; numeric
citations and numeric reference ordering are outside the project scope.

## Standards policy

Use requirements in this order:

1. The latest applicable ABNT standard, including its current corrections and errata.
2. The UFJF Centro de Difusão do Conhecimento (CDC) manual only when an ABNT rule is ambiguous; it must not override or add to an explicit ABNT requirement.
3. A documented project convention where ABNT leaves room for a choice.

The CDC manual is a secondary institutional guide, not a substitute for ABNT
standards, and it does not apply wholesale to the `article` template.

## Standards referenced by the project

The editions below identify the standards referenced by the current templates
and design. The repository intentionally does not link to or redistribute
ABNT standards. Reconfirm current editions, corrections, and amendments before
work that depends on a particular clause. In particular, the UFJF manual cites
older editions of some standards.

| Standard | Current edition / status | Project relevance |
| --- | ---: | --- |
| NBR 6022 | 2018 | Scientific-article structure (`article`) and appendix/annex designation in the reusable supplementary-material module. |
| NBR 6023 | 2025 | Reference construction; implementation work remains. |
| NBR 6024 | 2012 | Progressive section numbering and typographic hierarchy. |
| NBR 6027 | 2012 | Table of contents. |
| NBR 6028 | 2021 | Abstracts, reviews, and recensions. |
| NBR 6029 | 2023 | Books and booklets; its single-appendix/annex form is supported by the reusable supplementary-material module. |
| NBR 6034 | 2026 | Index presentation; no dedicated index feature is implemented. |
| NBR 10520 | 2023 | Author–date citation presentation (§6.1), direct-quotation formatting (§7.1), and explanatory notes (§8.2); numeric citations and reference notes are out of scope. |
| NBR 10719 | 2025 | Technical and scientific reports; no report template is implemented. |
| NBR 12225 | 2023 | Spine presentation; no dedicated spine feature is implemented. |
| NBR 14724 | 2024, corrected 2025 | Academic-work presentation (`academic_work`) and appendix/annex semantics in the reusable supplementary-material module. |
| NBR 15287 | 2025 | Research-project presentation; appendix/annex semantics are shared with the reusable supplementary-material module, but no project template is implemented. |
| IBGE, *Normas de apresentação tabular* | 3rd ed., 1993 | Numeric-table presentation, as referenced by NBR 14724. |

The standards list in an example is not a claim that the package implements
every requirement in each listed standard. Support boundaries and known gaps
are described below.

## Implementation status and known gaps

- Both templates and the shared component library are present.
- The `supplementary_material` module creates semantic appendix/annex headings; the active profile controls their visual formatting and pagination.
- `editorial_notes`, `footnotes`, `quotes`, and `links` have documented APIs.
- `footnotes` supports explanatory notes under NBR 10520:2023 §8.2. Package
  behavior is one continuous sequence through headings and pages; restarting
  at headings is explicitly unsupported. NBR 10520:2023 §8.2 recommends
  restarting explanatory-note numbering by chapter or part, so this is a known
  difference from that recommendation, not an implemented option. Reference
  notes and the numeric citation system are outside the project scope.
- `quotes` applies the presentation rules for direct quotations in NBR
  10520:2023 §7.1. Inline quotations use Typst's native quote rendering;
  block quotations use the package's shared formatter.
- The bibliography module exposes a `configure` entry point and author–date
  citation examples based on NBR 10520:2023 §6.1.
- Reference-list formatting is provisional. Reference types, optional fields,
  punctuation, capitalization, ordering, DOI/URL handling, access dates, and
  rendered layout need systematic verification against NBR 6023:2025.
- Typst 0.15.1 embeds Hayagriva 0.10.1. A known author-disambiguation defect
  can truncate author lists in references when different works share the
  first author's surname and publication year. The bibliography module notes
  document the limitation; affected output must not be treated as compliant.
- The smoke suite compiles the two templates and representative standalone
  bibliography examples. It does not validate visual layout, API diagnostics,
  or complete ABNT conformance; inspect rendered PDFs manually after changes.

The shared table formatter applies the IBGE frame rules, but does not generate
or validate table titles, sources, units, general notes, specific notes, or
data-dependent alignment. Those elements remain the author's responsibility
and must be checked against NBR 14724:2024 5.9 and IBGE 1993 4.2, 4.4–4.12.
The academic-work profile uses Typst's native `counter(page)` as the logical
page sequence. It resets that counter on the title page, hides numbers on
pre-textual pages, and excludes the cataloging-data verso from the logical
sequence. `here().page()` supplies the physical page index, independently of
the logical counter, and determines anverso/verso alignment. The
`first_page_number` option supports a continuous sequence across separately
compiled volumes.

The generated cataloging record always describes the document extent in
pages (`p.`). This is independent of whether the document is laid out for
printing on one or both faces. The package does not calculate physical leaves.

The page-exclusion wrapper restores the native page counter to the title-page
number after the cataloging content. This excludes the entire content span,
regardless of how many physical pages it occupies, without subtracting a
physical-page count from a logical page number. The wrapper is intended for the
cataloging-data verso, which immediately follows the title page in the
academic-work profile. Page-number visibility is managed by a Typst `state`,
because the custom page header needs to suppress its own number through every
physical page occupied by a pre-textual component.

These rules implement the academic-work pagination requirements in NBR
14724:2024 §5.3. NBR 15287:2025 §5.3 has a similar count-without-visible-number
rule for pre-textual pages, but the package does not provide a research-project
profile. NBR 6029:2023 §5.1 defines a book-specific rule for counting initial
leaves through the contents without numbering them. NBR 6022:2018 §6.1 only
requires pagination in a smaller, uniform type and does not define the same
front-matter counting sequence for articles. The current NBR 10719:2025 text
was not publicly accessible for clause-level verification during this review;
the package therefore does not claim to implement its pagination rules.

The smoke suite only confirms that representative documents compile. It does
not validate PDF layout or compiler diagnostics beyond build failures. Inspect
rendered output manually and do not claim complete ABNT conformance without
checking the relevant standard and rendered document.

## Typography and vertical rhythm

The common template preserves Typst's native `text.top-edge` and
`text.bottom-edge`, allowing line boxes to follow the selected font's metrics.
The package uses Typst's default `par.leading` value of `0.65em` as its
simple-spacing baseline. The academic-work profile scales that gap by `1.5`;
the article profile uses the simple baseline. These are practical Typst layout
conventions: `leading` is the gap between line boxes, not the baseline-to-baseline
distance. Natural font metrics therefore prevent a guarantee of identical physical
line heights across fonts.

`par.leading` is the gap between line boxes within a paragraph. `par.spacing`
is the gap between paragraph line boxes. The style module defines separate
`line_leading_*` and `paragraph_spacing_*` values, even where they currently
have the same numeric value. Profiles set them to matching values to maintain
a consistent vertical rhythm, but modules can use or override either property
independently.

Reusable blocks that should follow the surrounding text flow use
`above: auto` and `below: auto`, or leave the defaults untouched. Typst resolves
those values from the active paragraph spacing. Explicit numeric block margins
take precedence and are reserved for deliberate component-specific layout.
Heading blocks use automatic margins on both sides. In academic work, a weak
page break sends primary sections to a new page when the work is presented only
on the anverso, or to an odd page when it is presented on the anverso and verso.
Because the break is weak, it is ignored when the page is already empty. See
NBR 14724:2024 §5.2.2.
Outlined level-one headings own their page start; page containers are reserved
for standalone content whose heading is not outlined. Wrapping an outlined
heading in an additional `page()` element can create a blank page before
its own weak page break.

Typst uses `footnote.entry.gap` between separate footnote entries, while
`par.spacing` controls paragraph spacing inside an entry. NBR 14724:2024
§5.2.1 prohibits an additional blank line between notes, not the ordinary
spacing that keeps entries visually separate. The module therefore sets the
entry gap to `paragraph_spacing_of_smaller_text`, matching the paragraph
spacing inside a note instead of setting the gap to zero. Footnote text also
uses the profile's simple `leading` and `spacing`, a 5 cm separator, and the
smaller text size. Numbering remains continuous through headings and pages;
NBR 10520:2023 §8.2 recommends restarting explanatory-note numbering by
chapter or part, which Quati does not implement.

References use simple `leading` within each entry and one additional blank
simple-spaced line between consecutive entries (NBR 6023:2025 §6.3;
NBR 14724:2024 §5.2). The bibliography's `par.spacing` controls the native grid
gutter only inside the reference list. An outer block inherits the active
profile's automatic paragraph spacing at the list boundaries, so the first
entry follows the heading rhythm and the following content follows the normal
paragraph rhythm. These settings are declared in `common/style.typ` and applied
by `common/template.typ` only when a document uses the `academic_work` or
`article` profile. The bibliography module itself only configures CSL
citations, the reference list, and its optional title; an independent use of
the module inherits the surrounding document's Typst layout.
Long quotations use simple `leading` and paragraph spacing based on their
reduced font size; their external block margins inherit the active paragraph
spacing. Epigraphs unwrap a native block quote's body and attribution before
formatting so the epigraph font-size option is applied exactly once. Figure and
table titles, sources,
and legends use the smaller or common text size and simple paragraph settings
as applicable under NBR 14724:2024 §5.2. Table body cells retain the active
body text size and spacing.

PDF-only bookmarks are registered as semantic headings with no visible
rendering or reserved layout space. Keep the show rule scoped to the bookmark
helper so it cannot suppress ordinary headings. Review bookmark titles and
the vertical gap after visible supplementary-material headings in rendered
PDFs; the smoke suite does not measure these layout details.

Review the rendered fixtures in `tests/examples/quotes/`,
`tests/examples/footnotes/`, and `tests/examples/supplementary_material/` after
typography or heading changes. A successful build alone does not establish
correct spacing or prevent visual overlap.

## Next bibliography phase

Use NBR 6023:2025 §§7–8 as the basis for the reference-list work: cover every
reference model and normative example, plus the cross-cutting rules for
transcribing elements. For each fixture, record the source metadata, clause or
example and printed page, Hayagriva's parsed representation, the CSL behavior,
and the expected rendered reference. Include permitted missing-field and
combined-field cases. Mark cases unsupported by Hayagriva's data model instead
of silently omitting them.

The [bibliography module guide](modules/README.md#bibliography) records the
current API and processor limitation. Keep fixture metadata, normative
references, parsed Hayagriva data, CSL behavior, and expected rendered output
together when extending reference coverage.

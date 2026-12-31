# Project guide

## Purpose and architecture

`quati-abnt` is a Typst package with two document templates and reusable
feature modules.

| Layer | Contents |
| --- | --- |
| Templates | `article` and `academic_work`, each exposed through a public `configure()` function |
| Profile configuration | Profile-specific base sizes, leading, paragraph spacing, heading scales, and pagination options |
| Shared components | Reusable font families, scales, headings, figures, tables, equations, and glossary |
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
The common style module defines shared dimensionless scales and reusable
component dimensions. Each profile's `style.typ` defines its own base font size
and the default scale factors for body `leading` and paragraph `spacing`.
`configure()` resolves those factors into lengths using the selected
`base_font_size`, so changing the base size scales the profile's rhythm
consistently.

`par.leading` is the gap between line boxes within a paragraph; it is not the
baseline-to-baseline distance. `par.spacing` is the gap between paragraphs.
They are independent properties and retain separate names and configuration
parameters even when a profile assigns them the same value. Typst's default
simple line-leading factor is `0.65em`; the article profile uses that baseline,
while the academic-work profile scales leading and paragraph spacing by `1.5`.
Natural font metrics remain active, so these conventions do not guarantee
font-independent baseline distances.

The names distinguish dimensionless ratios from dimensions: `font_scale_*`
values are ratios, `font_size_*` values are text-size lengths,
`line_leading_*` values configure `par.leading`, and
`paragraph_spacing_*` values configure `par.spacing`. `configure()` returns
functions that close over immutable profile settings. The academic-work
profile binds duplex printing, first-page numbering, and typefaces to its
page functions; the only profile-owned `state` tracks page-number visibility
while pre-textual pages are composed.

Reusable blocks that should follow the surrounding text flow use
`above: auto` and `below: auto`, or leave the defaults untouched. Typst resolves
those values from the active paragraph spacing. Explicit numeric block margins
take precedence and are reserved for deliberate component-specific layout.
The common template applies one shared `format_heading` show rule to both
profiles. Heading blocks reserve one `em` of their own font size above and
below; this is a project convention that produces a distinct heading rhythm
without inheriting the article or academic-work paragraph spacing. The
academic-work profile supplies only a pre-heading page-break callback for
outlined primary headings; duplex printing sends those headings to odd physical
pages. A weak break is ignored when the current page is already empty. See NBR
14724:2024 §5.2.2.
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
NBR 14724:2024 §5.2). `common/template.typ` scopes simple leading and the
inter-entry `par.spacing` to the native bibliography. It does not override
`block` margins: doing so also affects nested blocks produced by CSL and can
collapse or overlap reference content. Each reference block therefore retains
Typst's automatic margins, preserving the inter-entry gap and the transition
to the following heading.

The bibliography module emits its configured title as a separate unnumbered
level-one heading. The shared heading formatter gives it margins based on its
own font size; adjacent block margins collapse to the larger value, so the
heading controls the title-to-first-entry and last-entry-to-next-heading gaps
when its margin is at least as large as the bibliography's automatic margin.
The same rule applies to ordinary headings throughout both profiles. The
bibliography spacing settings apply only to `academic_work` and `article`; an
independent use of the bibliography module inherits the surrounding document's
Typst layout.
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

## Pre-textual lists, summary, and glossary

The academic-work template follows the ordering in NBR 14724:2024 §4.2.1:
list of illustrations (§4.2.1.9), list of tables (§4.2.1.10), list of
abbreviations and acronyms (§4.2.1.11), list of symbols (§4.2.1.12), then the
summary (§4.2.1.13). The summary is the final pre-textual element under NBR
6027:2012 §4.1(a).

The list and summary titles share `include_pre_textual_list_heading` in
`src/academic_work/components/heading.typ`. They are unnumbered, centered
headings, as required by NBR 14724:2024 §5.2.3 and NBR 6024:2012 §4.1(h).
Their typography follows the primary-section heading style
(NBR 6024:2012 §4.1(h)); setting `heading_emphasis: "larger"` scales
them with the same heading rule as section titles. The current 12 pt body and
1.083333 heading scale (about 13 pt) are project typography conventions; the
standards do not prescribe this exact size contrast. Pre-textual list titles
are not added to the summary (NBR 6027:2012 §6.3).

The list implementations share two renderers. `list_of_outlines.typ` uses
Typst outline entries for illustrations and tables, preserving document order
and the source element's specific label, em dash, title, and page (NBR
14724:2024 §§4.2.1.9–10). Combining illustration kinds in one list is the
project convention for this template; the standard recommends separate lists
by type when needed. Entry text uses the body typeface; the dotted leader and
right-aligned page number are project conventions. Table entries are selected
separately from the illustration outline. Each nonempty pre-textual list starts
on a new page, while lists with no used entries create no page; these are page
management conventions of the template.

`simple_pre_textual_list.typ` renders abbreviation and symbol rows with a
three-column grid: an auto-sized label, a dedicated em-dash column, and a
flexible meaning column. Abbreviations are kept in alphabetical order by the
visible short form (NBR 14724:2024 §4.2.1.11). The standard recommends separate
lists for each type; this template keeps a combined abbreviations/acronyms
list as a project convention. Symbols stay in order of first appearance in the
text (NBR 14724:2024 §4.2.1.12). `symbol_entries` must be supplied in that
order; the renderer preserves array order and does not calculate first-use
positions. The standard's examples place an em dash between each label and
its meaning, but do not prescribe the dash's horizontal alignment. Quati
right-aligns the dash column as a typographic convention. The fixed dash-column
width, 0.25 em gutters, regular-weight labels, and use of the body typeface are
also project conventions; row spacing inherits the active profile. The
abbreviation data is maintained in alphabetical order by its visible label;
the renderer does not silently reorder user-supplied data.

The academic-work example glossary is globally alphabetized (NBR 14724:2024
§4.2.3.2). Glossarium 0.5.10 sorts by technical `key`, so the example data uses
keys that preserve the intended Portuguese alphabetical order. Accent folding
is an implementation convention; the standard requires alphabetical order but
does not specify a collation algorithm. Glossarium also supports `group`, and
Quati passes it through unchanged. Authors may use groups and remain responsible
for the resulting organization and ordering of their glossary.
The visible short term remains the rendered label. The NBR 14724:2024
§4.2.3.2 example uses a colon between term and definition but does not state
that separator as a mandatory rule. The shared renderer uses a period as an
editorial convention. Glossarium's native group headings are forced to level 2
and are unnumbered, so the shared heading formatter centers them in the same
way as the main glossary heading.

The article template's example glossary retains subject groups as a project
content convention. Both profiles preserve Glossarium's native group behavior;
the templates do not validate, remove, or prohibit groups.

The summary is generated from outlined headings and post-textual elements.
Its title uses the same centered primary-heading style (NBR 6027:2012 §6.1),
entry hierarchy follows the document's heading hierarchy (§6.2), pre-textual
items are omitted (§6.3), section indicators are left-aligned (§5.1), titles
align at the title margin of the longest indicator, including post-textual
items (§5.2), page numbers are right-aligned (§5.4), and electronic entries
are hyperlinks (§5.7). The project adds dotted leaders and uses one grid whose
auto-sized indicator column is shared by all entries; this is a layout
convention that implements the alignment recommendation without measuring each
heading. Visible links use the documented dark blue-violet project color; NBR
14724:2024 §5.1 otherwise specifies black text, so the link color is an
intentional digital-document convention rather than a claim of strict print
conformity.

For lists and the summary, the shared page wrapper handles page creation
and suppression of pre-textual page numbers under NBR 14724:2024 §5.3. List
entries use the document body typeface as a project convention. Body text and
list rows inherit the
active profile's line spacing: 1.5 in `academic_work` under §5.2, and simple
spacing in `article` as a project convention. The summary preserves each
heading's typographic hierarchy, so its first-level entries scale with the
headings in the document (NBR 6027:2012 §6.2). All entry titles share the margin
after the widest section indicator, including unnumbered post-textual entries;
continuation lines align with the title rather than the page margin. Typst's
native `outline` supplies entry discovery, numbering prefixes, page references,
links, and leader layout. The package customizes its entry rendering to retain
the project's heading typography and the shared indicator margin. The standards
do not prescribe the 13 pt/12 pt scale used when larger headings are enabled;
that scale is a project convention.

The bibliography module sets the native bibliography title to `none` and
emits its configured title as a separate unnumbered level-one heading. This
keeps one visible and outlined title, and one summary/PDF-bookmark entry for
References. The summary lists document divisions and parts in document order
(NBR 6027:2012 §3.4).

The profile scopes simple leading and inter-entry paragraph spacing to the
native bibliography and leaves its generated blocks untouched. Explicit block
margin overrides reach nested CSL layout blocks as well as the outer reference
blocks, so they can collapse lines or make adjacent entries overlap.
The package uses auto-sized grid tracks for heading numbering and footnote
markers. The summary measures the widest formatted section indicator to reserve
a shared title margin, then delegates entry discovery, page references, links,
continuation-line alignment, and leaders to Typst's native `outline`. The figure
formatter retains one contextual `measure` because captions and source notes
must be constrained to the intrinsic width of arbitrary figure content under
NBR 14724:2024 §5.8; an auto grid track could be widened by a longer caption or
note and would no longer enforce that limit.

## Next bibliography phase

Use NBR 6023:2025 §§7–8 as the basis for the reference-list work: cover every
reference model and normative example, plus the cross-cutting rules for
transcribing elements. For each fixture, record the source metadata, clause or
example and printed page, the CSL rules exercised, the output produced by the
pinned native Typst compiler, and the expected rendered reference. Include
permitted missing-field and combined-field cases. Mark cases that the native
Typst/CSL pipeline cannot express instead of silently omitting them.

The [bibliography module guide](modules/README.md#bibliography) records the
current Typst-only API and known processor limitations. Keep fixture metadata,
normative references, CSL behavior, compiler output, and expected rendered
output together when extending reference coverage. Quati remains a Typst
package: do not add a separate Rust, Hayagriva, or CSL processor implementation.

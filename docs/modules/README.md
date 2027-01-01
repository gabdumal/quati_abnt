# Reusable modules

The feature modules can be used without the `article` or `academic_work`
template. Each `configure()` function returns an immutable configuration
dictionary.
Modules that transform a document expose the transformer as `.apply`; modules
that provide reusable functions expose them under `.components`. Use the
relevant field rather than passing the configuration dictionary itself to a
`show` rule.

## Document profile configuration

The `article` and `academic_work` modules expose public `configure()`
functions. Each call requires the complete document metadata through
`metadata: metadata_of_document` and returns functions bound to those metadata
and the immutable settings rather than updating package-wide state. Both
profiles return a configured `apply` function and `components`;
`academic_work` also returns `pages`, whose functions are bound to the selected
typefaces, pagination mode, and logical first-page number. The generated
projects store this result in `profile.typ` and expose its configured functions
through `components.typ`.

`common/style.typ` owns the single default absolute text size
(`base_font_size_by_default: 12pt`), shared font families, scales, and relative
component dimensions. The `article` and `academic_work` profile styles do not
define another base size; they derive their default leading and paragraph
spacing from shared `em` dimensions. Their defaults are `0.65em` for the
article and `0.975em` for academic work.

In a profile's `configure()` API, `base_font_size` is the one absolute text-size
setting, while `line_leading_of_body` and `paragraph_spacing_of_body` are
independent length overrides. Prefer `em` values for those overrides so they
follow the active text size. `heading_emphasis` selects `"uppercase"` or
`"larger"`; after validating this option, `configure()` resolves the internal
`font_scale_of_heading_text` to `1` or `1.083333`, respectively. The ratio is
not a public option or a fixed value in `common/style.typ`. The
`common_text` and `highlighted_text` roles select typeface/typographic role,
not size: highlighted text may remain at the common text size.

## Bibliography

The bibliography module provides author–date citations and a reference list.
Numeric citations and numeric reference ordering are not supported.

The module configures the ABNT CSL styles for citations and reference entries
and can provide a custom bibliography title. It sets the native bibliography
title to `none` and emits the requested title as a separate, unnumbered native
level-one heading. This keeps the title under the active profile's heading rules
and gives it one summary and PDF-bookmark entry. The module does not set
paragraph leading or spacing; when used independently, it inherits the
surrounding document's Typst layout.

The `academic_work` and `article` templates scope simple leading and one blank
simple-spaced line between consecutive references (NBR 6023:2025 §6.3;
NBR 14724:2024 §5.2). This gap uses the shared
`spacing_equal_to_empty_line` definition. This is also used
between an abstract's body and its keyword paragraph. The templates leave the bibliography's generated blocks untouched:
block margin overrides also affect nested CSL layout blocks and can collapse or
overlap reference content. The shared heading formatter supplies explicit
margins relative to each heading's own font size. Since Typst collapses adjacent
block margins to the larger value, those heading margins govern the transitions
into and out of the reference list whenever they are at least as large as the
bibliography's automatic margins.

```typst
#let bibliography = quati-abnt.bibliography.configure(title: "References")
#show: bibliography.apply
#let cite_in_prose = bibliography.components.cite_in_prose

#cite(<source_key>)
#cite_in_prose(<source_key>, supplement: "p. 12")
#bibliography("references.bib")
```

`title` is optional. `cite_in_prose` takes one Typst label as its first argument, matching native `#cite`; do not pass a string or an array of keys.
Its optional named arguments are `supplement` and
`title_of_authorless_citation`.
Supply the latter when a narrative citation needs a title because the pinned Hayagriva version does not apply the CSL title substitute in that citation path.

**Known limitation:** the Hayagriva version embedded in Typst 0.15.1 can
truncate reference author lists when different works share a first-author
surname and publication year. CSL alone cannot reliably correct this defect.
Reference-list formatting remains provisional and needs systematic checking
against NBR 6023:2025.

## Editorial notes

Editorial notes provide comments for authors and collaborators. They are
separate from explanatory footnotes and can be hidden in a final document.

```typst
#let notes = quati-abnt.editorial_notes.configure(
  font_family: "Liberation Sans",
  visible: true,
)

#notes.components.editorial_note[Review this passage.]
#notes.components.todo_note[Check the source before publication.]
```

`font_family` optionally changes only the note typeface; omit it or set it to
`none` to inherit the surrounding font. The module does not set font size or
paragraph spacing. `visible: false` suppresses configured notes. Every call
to `configure` returns an independent set of constructors, including
`create_status_note`, `todo_note`, `progress_note`, `done_note`,
`open_discussion_note`, and `closed_discussion_note`.

## Footnotes

The footnotes module formats native Typst footnotes as explanatory notes at the
bottom of the page:

```typst
#let footnotes = quati-abnt.footnotes.configure()
#show: footnotes.apply
```

Package behavior is one continuous numbering sequence through headings and
pages; restarting at headings is explicitly unsupported and is not an option.
NBR 10520:2023 §8.2 recommends restarting explanatory-note numbering by
chapter or part, so this package behavior differs from that recommendation.
The module does not provide reference notes, margin notes, or endnotes.
Article-author curriculum annotations use asterisks numbered directly from
their authors' positions in the metadata array. The article profile derives the
number of those annotations from `metadata.authors.len()` and offsets the
displayed numbers of later native explanatory footnotes by that count. It does
not maintain an auxiliary state or reset Typst's native footnote counter.

Footnote entry sizing is proportional to the active text flow. Establish the flow's base text size before page content; the module does not assume the ABNT 12 pt default.
Typst 0.15.1 applies an intrinsic 0.85em scale to footnote entries, which the module compensates for before applying the shared smaller text size.
Typst uses `footnote.entry.gap` for the distance between separate
entries, while `par.spacing` controls paragraph spacing inside each entry.
Under NBR 14724:2024 §5.2.1, there is no additional blank line between notes; the entries should retain the ordinary spacing used inside a note. The module therefore sets `gap` to `paragraph_spacing_of_simple_text` rather than zero.
The note uses the shared `line_leading_of_simple_text` and `paragraph_spacing_of_simple_text` dimensions. They remain distinct settings even though the project currently assigns both the same default value.

## Links

The links module colors hyperlinks, citations, cross-references, and footnote markers.
It is optional in standalone documents, but the starter projects
activate it by default.
Its default color is
`quati-abnt.links.style.color_of_hyperlinks` (`oklch(15%, 0.17, 264.05deg)`).
The starter projects activate this default with:

```typst
#let links = quati-abnt.links.configure(
  color: quati-abnt.links.style.color_of_hyperlinks,
)
#show: links.apply
```

This dark blue-violet color is an intentional project style, not a claim of strict conformity with NBR 14724:2024 §5.1's black-text recommendation.
Omit the module in a standalone document to leave links untouched, or pass
`color: none` to let links inherit the surrounding text color. To choose a
different color, pass it explicitly:

```typst
#let links = quati-abnt.links.configure(color: blue)
#show: links.apply
```

## Equations

The shared template applies `font_family_of_math_equations` to native Typst
`math.equation` elements. The custom `equation` component instead uses
`font_family_of_math_text`; the profile configuration binds that family to the
component returned in `.components`. The shared template uses Typst's
`"(1.1)"` equation-numbering pattern by default. Typst displays a single
component (for example, `(1)`) when there is
no sub-equation level; `(1.1)` appears when sub-equation numbering is active.
This is a project default; NBR 14724:2024 §5.7 recommends numbering equations
when necessary but does not prescribe this numbering pattern. A document that
needs unnumbered equations can override it with
`#set math.equation(numbering: none)`.

## Quotes

The quotes module formats inline and block quotations. Inline quotations use
Typst's native `quote` rendering; block quotations use the shared formatter.
The academic-work epigraph component reuses this formatter. It also accepts a
native `quote(block: true)` element and unwraps its body and attribution before
formatting, so the epigraph's `smaller_font` option controls the final size once
instead of inheriting or compounding the block-quotation reduction.

```typst
#let quotes = quati-abnt.quotes.configure()
#show: quotes.apply

#quote[An inline quotation.]
#quote(block: true)[A longer quotation.]
```

The author selects the block form; the module does not infer quotation length
from the rendered line count. Attribution and source information remain the
author's responsibility.

## Tables

The shared table formatter applies the tabular frame conventions from IBGE
1993 §§4.3.1–4.3.3. It leaves cell font size and column alignment to the active
text flow and the table's actual data. Bold header cells are a project
convention, not an IBGE requirement.

```typst
#quati-abnt.common.components.format_table(
  [
    #table(
      columns: 2,
      table.header([Ano], [Quantidade]),
      [2024], [12],
      [2025], [18],
    )
  ],
  internal_vertical_rules: true,
)

Fonte: elaboração própria (2026).
```

`internal_vertical_rules` defaults to `false`; enable it only when vertical
separators help distinguish header/data groups (IBGE 1993 §4.3.2). The table
formatter does not generate titles, sources, units, general notes, specific
notes, or numeric alignment. NBR 14724:2024 §5.9 and IBGE 1993 §§4.2, 4.4–4.12
require those items when applicable. A source line is required; the example
uses `elaboração própria (2026)` for an author-produced table (NBR 14724:2024 §5.9
and IBGE 1993 §4.10). The generated source helper appends the document year
by default; pass `year: none` to omit it or a content value to override it.


### Author-created source statements

The profile's `configure(metadata: metadata_of_document)` call binds the
common `source_for_author_created_content` and `format_figure` components to
the complete document metadata. The generated `components.typ` exposes
`source_for_author_created_content()` for source lines such as those required
for author-produced figures and tables. Its `year` parameter defaults to
`auto`, which appends the publication year from `metadata_of_document` in
parentheses after `elaboração própria`. Set `year: none` to omit the year, or
supply content/string explicitly to override the document year:

```typst
#source_for_author_created_content()
#source_for_author_created_content(year: none)
#source_for_author_created_content(year: [2024])
```

When `format_figure` is used through the generated template `components.typ`
and `source` is omitted, its default author-created source line uses the same
metadata year. Provide an explicit `source` to replace that line, or
`source: false` to opt out. The year is required in both profiles' complete
document metadata.

## Supplementary material

The standalone `supplementary_material` namespace defines the semantic labels
and PDF-outline headings for appendices and annexes. It deliberately does not
set font family, font size, capitalization, alignment, line leading, paragraph
spacing, page breaks, or pagination. The active profile's heading rules format
the semantic level-one heading.

```typst
#quati-abnt.supplementary_material.include_appendix(
  title: [Instrumento de coleta],
  label: <apêndice:instrumento>,
)[Conteúdo do apêndice.]

#quati-abnt.supplementary_material.include_annex(
  title: [Documento de referência],
  label: <anexo:documento>,
)[Conteúdo do anexo.]
```

Each category has an independent uppercase-letter sequence (`A` through `Z`,
then `AA`, `AB`, and so on). `lettered` defaults to `true`, matching NBR
14724:2024 §§4.2.3.3–4, NBR 15287:2025 §§4.2.3.3–4, and NBR 6022:2018
§§5.3.3–4. For the single-item form permitted by NBR 6029:2023 §§4.2.3.4–5,
set `lettered: false`; use this only when the corresponding appendix or annex
sequence contains one item. NBR 6022:2018 also explicitly requires centering;
NBR 14724:2024 and NBR 15287:2025 require the same typographic emphasis as a
primary section and center appendix/annex titles as unnumbered headings. These
presentation decisions are delegated to the active profile, not duplicated in
the semantic module.

The current NBR 10719 edition is 2025. Its full supplementary-material clauses
were not available for this review, so compatibility with that edition is not
claimed yet. Examples covering standalone defaults, a 24 pt flow, `academic_work`,
and `article` are in `tests/examples/supplementary_material/`.

## Shared components

The `common` namespace also exposes reusable components for figures, equations,
titles, language-aware text, and glossary entries. These helpers do not apply
the complete article or academic-work profile.

Glossarium 0.5.10 sorts glossary entries by their technical `key` and does not
expose a separate sort key. Since NBR 14724:2024 §4.2.3.2 requires alphabetical
order, choose keys that sort in the same order as the visible term. In
Portuguese lists, choose keys that preserve the intended collation; keep the
displayed spelling in `short`.
The templates pass Glossarium's `group` field through unchanged. Grouping is
available to document authors; authors who use it are responsible for ensuring
the resulting organization meets their document's ordering requirements.

The foreign-language helper also applies emphasis as a project convention;
NBR 14724:2024 does not prescribe automatic italics solely because content is
in another language.

Editorial notes are collaboration annotations, not an ABNT document element.
Hide them in a final document with `visible: false`.

Consult the exported names in `src/common/components/lib.typ` and validate the
resulting document against the target standard and institution.

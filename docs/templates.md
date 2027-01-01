# Templates and document metadata

The package provides two independent templates. Both use the same complete
`metadata_of_document` object. The article profile combines language metadata
and its author array; the academic-work profile also combines the institutional,
examination, degree, and publication information required by its front matter.

## Create and organize a document

Initialize the package with:

```bash
typst init @preview/quati-abnt:0.3.0
```

The generated project contains `article/main.typ` and
`academic_work/main.typ`. Each is the entry point for one document profile.
Each profile also has a `profile.typ` module that imports the complete
`metadata_of_document` object and passes it to the public `configure()`
function. Configuration validates and binds the metadata-aware components
once. The main file applies `profile.apply`, while `components.typ` exposes the
configured components and, for academic work, configured page functions.
The usual project structure separates profile configuration, data,
components, and content:

```text
article/
├── main.typ
├── profile.typ
├── components.typ
├── data/
│   ├── data.typ
│   ├── bibliography.bib
│   ├── glossary.typ
│   └── terms.typ
└── content/
    ├── pre_textual.typ
    ├── textual/main.typ
    └── post_textual.typ
```

The academic-work project follows the same pattern with additional
pre-textual pages. Both profile-specific `components.typ` files obtain
`source_for_author_created_content` and `format_figure` directly from
`profile.components`; the common configuration has already bound their default
source year and figure source to the complete metadata object. Remove the
template directory you do not use.

## Document metadata

Define `metadata_of_document_by_language` in `data/data.typ`. Each language
entry groups its title and abstract so translations cannot become misaligned:

```typst
#let metadata_of_document_by_language = (
  main_language: (
    language: "pt-BR",
    document_title: (
      text: [Guia de redação],
      subtitle: [artigo científico], // Optional; use none when absent.
    ),
    abstract: (
      element_title: [RESUMO],
      body: [Texto do resumo em português.],
      keywords_title: [Palavras-chave],
      keywords: ("primeira palavra-chave", "segunda palavra-chave"),
    ),
  ),
  foreign_languages: (
    (
      language: "en-US",
      document_title: (
        text: [Writing guide],
        subtitle: [scientific paper],
      ),
      abstract: (
        element_title: [ABSTRACT],
        body: [Abstract text in English.],
        keywords_title: [Keywords],
        keywords: ("first keyword", "second keyword"),
      ),
    ),
  ),
)
```

Each language bundle has exactly three top-level fields: `language`,
`document_title`, and `abstract`. The title has `text` and optional `subtitle`;
the abstract has `element_title`, `body`, `keywords_title`, and a non-empty
`keywords` array. Use `foreign_languages: ()` when no translation is required.

After defining the individual data variables, finish the file by creating
`metadata_of_document`. It combines `metadata_of_document_by_language` with
all other variables from that file. For the article profile, the aggregate
includes `authors` and the required publication `year`. For academic work,
it also includes `advisors`, `examination_committee`, `organization`,
`institution`, `department`, `program`, `type_of_work`, `degree`,
`degree_topic`, `area_of_concentration`, `address`, `year`, `volume_number`,
`approval_date`, and `custom_nature`.

Pass this same complete object to the profile's `configure(metadata: ...)`
call. Configuration binds it to the document transformation and metadata-aware
components. Page components that need document-wide information read the fields
they need from `metadata`; callers no longer need to import and pass each
author, institutional, or publication variable separately. Components that
operate on one language continue to receive that language's bundle. The article
aggregate includes `authors: authors` and `year: year`. The academic-work
aggregate adds the other variables in its data file, for example:

```typst
#let metadata_of_document = (
  ..metadata_of_document_by_language,
  authors: authors,
  advisors: advisors,
  examination_committee: examination_committee,
  organization: organization,
  institution: institution,
  department: department,
  program: program,
  type_of_work: type_of_work,
  degree: degree,
  degree_topic: degree_topic,
  area_of_concentration: area_of_concentration,
  address: address,
  year: year,
  volume_number: volume_number,
  approval_date: approval_date,
  custom_nature: custom_nature,
)
```

Language tags use the supported subset
`language[-Script][-REGION]`, such as `pt-BR`, `en`, and `zh-Hant-TW`. Tags are
case-insensitive. Numeric regions, extensions, variants, and private-use
subtags are not supported.

The template applies each language tag to its title and abstract and handles
foreign-language emphasis automatically. Keep translated titles and abstracts
together in one `foreign_languages` entry; do not create separate title and
abstract lists or wrap managed content manually in `emph`, `text(lang: ...)`,
or `foreign_language`.

## Profile configuration

Both public templates expose a functional configuration API. Call
`quati-abnt.article.configure(...)` or
`quati-abnt.academic_work.configure(...)` once in `profile.typ`. Each call
receives the complete required `metadata_of_document` object and returns a
dictionary of functions bound to that metadata and the selected options; it
does not mutate package-wide settings.

The article profile returns `apply` and `components`. The academic-work
profile returns `apply`, `components`, and `pages`. The page functions are
preconfigured with the font families, duplex-printing mode, logical first-page
number, and heading settings selected by `configure()`.

The generated `profile.typ` passes the metadata to `configure()` and exports
the configured transformation as `apply`. The main file applies it directly:

```typst
// profile.typ
#import "packages.typ": quati-abnt
#import "data/data.typ": metadata_of_document

#let profile = quati-abnt.article.configure(
  metadata: metadata_of_document,
)
#let apply = profile.apply

// main.typ
#import "profile.typ": apply
#show: apply
```

Use `profile.components` in `components.typ`; for the academic-work profile,
use `profile.pages` there to expose the configured front-matter and glossary
page functions to the content files. This ensures the template, components,
and pages use the same profile configuration.

## Article

Use `article` for scientific papers. Its template requires a main-language
abstract; translated title-and-abstract bundles are optional. The generated
`profile.typ` calls
`quati-abnt.article.configure(metadata: metadata_of_document)` and provides
these settings:

- `base_font_size`: document text size, 12 pt by default.
- `font_family_of_common_text`: the typeface for body copy and most content.
- `font_family_of_highlighted_text`: the typeface for the main title, author
  list, and headings. In `academic_work`, it also styles the cover, title page,
  cataloging-in-publication page, and approval page.
- `font_family_of_math_equations`: the typeface for native Typst
  `math.equation` elements.
- `font_family_of_math_text`: the typeface for the package's custom
  `equation` component.
- `font_family_of_monospaced_text`: the typeface for code and raw text.
- `line_leading_of_body` and `paragraph_spacing_of_body`: independent lengths
  for the gap between lines within a paragraph and between paragraphs. Their
  defaults are relative to the active text size: `0.65em` in `article` and
  `0.975em` in `academic_work`. Use `em` for overrides when the rhythm should
  scale with `base_font_size` (12 pt by default).
- `heading_emphasis`: `"uppercase"` or `"larger"`.
- `scale_of_margin_of_heading_block`: vertical margin above and below each
  heading block, as a multiple of the heading's own font size; the article
  default is `1`.
- `page_numbering_enabled`: show page numbers in the header.

After validating `heading_emphasis`, the profile resolves the internal
`font_scale_of_heading_text`: it is `1` for the default `"uppercase"` treatment
and `1.083333` for `"larger"`. This calculated ratio is kept in the internal
configuration; it is not a public numeric option or a fixed constant in
`common/style.typ`. `font_scale_of_smaller_text` remains an independent shared
ratio. The `highlighted_text` role also remains independent of heading size.
The article's visible main- and translated-language titles are ordinary text
rather than semantic section headings, but use the same level-one heading
typography: bold uppercase at scale `1`, or bold at scale `1.083333` when
`heading_emphasis: "larger"`. The `authors` array is part of
`metadata_of_document`; the opening component reads it from that object.
Choose larger headings without supplying a numeric scale:

```typst
#import "packages.typ": quati-abnt

#import "data/data.typ": metadata_of_document

#let profile = quati-abnt.article.configure(
  metadata: metadata_of_document,
  heading_emphasis: "larger",
)
```

The main file applies `profile.apply`.
The generated `/content/pre_textual.typ` composes the opening, foreign-language
titles, and abstracts from `metadata_of_document`. Write the paper in
`/content/textual/main.typ`; split it into additional files with `#include` as
needed. Appendices, annexes, and acknowledgments in `/content/post_textual.typ`
are optional.

## Academic work

Use `academic_work` for a thesis, dissertation, or monograph. It requires the
same main-language metadata and at least one foreign-language title-and-abstract
bundle. In addition to the shared metadata, supply the information used by the
cover, title page, cataloging record, and approval page:

- authors and advisor(s); each advisor record must define `is_co_advisor` as
  `true` or `false`; the role is explicit and does not depend on array order;
- examination committee members;
- organization (university), with optional institution (faculty) and department;
- program or course, type of work, degree, and topic of the degree;
- optional area of concentration;
- publication address and year;
- optional volume number and approval date.

Use `custom_nature` to provide a custom statement describing the nature of the
work; when present, the `program` and `degree` fields are ignored.

The generated `profile.typ` calls
`quati-abnt.academic_work.configure(metadata: metadata_of_document)`.
Its settings include all article typography options, with
`scale_of_margin_of_heading_block` defaulting to `1.5` for academic work (the
article default is `1`), plus:

- `print_on_both_sides`: select mirrored margins, alternate page-number
  alignment, and start primary sections on odd physical pages.
- `first_page_number`: set the logical number assigned to the title page.
  The default is `1`. For a separately compiled later volume, set it to the
  final logical page number of the preceding volume plus one.
- `page_numbering_enabled`: print page numbers in the header.

The academic-work configuration returns `apply`, `components`, and
`pages`. Content files should import the configured page functions exposed by
the generated `components.typ`; they should not call raw module page functions.

The `print_on_both_sides` option follows NBR 14724:2024 terminology: a
`folha` has two faces, the *anverso* and the *verso* (§3.17), and the
pagination rules distinguish work presented only on the anverso from work
presented on the anverso and verso (§§5.1, 5.2.2 and 5.3). NBR 14724:2024
§5.1 recommends presenting textual and post-textual elements on both faces
in printed copies; the package default is nevertheless `false`, which suits
digital output and printing only on the anverso. Set it to `true` for
presentation on both faces; this mirrors the margins, alternates page-number
alignment, and starts primary sections on odd pages.

The generated cataloging record always describes the document extent in
pages (`p.`). This is independent of `print_on_both_sides`; the package does
not convert the logical page count into a physical-leaf count. If your
institution supplies a cataloging record, import it with
`include_page_for_custom_cataloging_in_publication` instead of using the
generated record.

The pre-textual files compose optional errata, dedication, acknowledgments,
and epigraph pages, followed by the title, approval, cataloging, and abstract
pages. The main text belongs in `/content/textual/main.typ`. Appendices and
annexes are optional post-textual elements.

## Bibliography, glossary, and terms data

Store references in `data/bibliography.bib`. Define abbreviations, glossary
entries, and symbols in `data/glossary.typ`; define common terms that should
not appear in the glossary in `data/terms.typ`. See the
[bibliography module guide](modules/README.md#bibliography) for citation
configuration and known processor limitations.

For `academic_work`, keep `abbreviation_entries` alphabetized by the visible
`short` value (NBR 14724:2024 §4.2.1.11). The template uses one combined list
for abbreviations and acronyms as a project convention, although the standard
recommends separate lists by type. Keep `symbol_entries` in order of first
appearance in the text (§4.2.1.12); the renderer preserves the array order,
so maintain the data in first-use order. The example glossary is alphabetized
(§4.2.3.2). Glossarium 0.5.10 sorts by `key`; use a key that preserves the
visible term's Portuguese order when needed. Grouping is supported and passed
through unchanged; authors who choose groups are responsible for the resulting
organization and ordering.

The public `include_page_for_list_of_abbreviations` and
`include_page_for_list_of_symbols` functions retain the optional
`invisible: true` mode. It registers the Glossarium entries without creating
a visible pre-textual page.

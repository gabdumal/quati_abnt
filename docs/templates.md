# Templates and document metadata

The package provides two independent templates. Both use the same structured
language metadata; the academic-work template adds the institutional and
examination information required for its front matter.

## Create and organize a document

Initialize the package with:

```bash
typst init @preview/quati-abnt:0.3.0
```

The generated project contains `article/main.typ` and
`academic_work/main.typ`. Each is the entry point for one document profile.
The usual project structure separates data, components, and content:

```text
article/
├── main.typ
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
pre-textual pages. Remove the template directory you do not use.

## Shared language metadata

Define `metadata_of_document` in `data/data.typ`. Each language entry groups its
title and abstract so translations cannot become misaligned:

```typst
#let metadata_of_document = (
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

Language tags use the supported subset
`language[-Script][-REGION]`, such as `pt-BR`, `en`, and `zh-Hant-TW`. Tags are
case-insensitive. Numeric regions, extensions, variants, and private-use
subtags are not supported.

The template applies each language tag to its title and abstract and handles
foreign-language emphasis automatically. Keep translated titles and abstracts
together in one `foreign_languages` entry; do not create separate title and
abstract lists or wrap managed content manually in `emph`, `text(lang: ...)`,
or `format_text_for_foreign_language`.

## Article

Use `article` for scientific papers. Its template requires a main-language
abstract; translated title-and-abstract bundles are optional. The main file
calls `quati-abnt.article.template` and accepts these principal
settings:

- `metadata`: the shared language metadata described above (required).
- `base_font_size`: document text size, 12 pt by default.
- `font_family_of_common_text`, `font_family_of_highlighted_text`,
  `font_family_of_math_text`, and `font_family_of_monospaced_text`: typefaces
  for each text context.
- `highlight_heading_with_larger_text`: choose larger heading text instead of
  uppercase emphasis.
- `page_numbering_enabled`: show page numbers in the header.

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

- authors and advisor(s);
- examination committee members;
- organization (university), with optional institution (faculty) and department;
- program or course, type of work, degree, and topic of the degree;
- optional area of concentration;
- publication address and year;
- optional volume number and approval date.

Use `custom_nature` to provide a custom statement describing the nature of the
work; when present, the `program` and `degree` fields are ignored.

The main file calls `quati-abnt.academic_work.template`. Its
shared font and heading settings match the article template. It also accepts
`print_on_both_sides` to select the pagination mode and
`page_numbering_enabled` to print page numbers in the header, and
`first_page_number` to set the logical number assigned to the title page. The
default is `1`. For a separately compiled later volume, set it to the final
logical page number of the preceding volume plus one; this preserves the single
continuous sequence required by NBR 14724:2024 §5.3.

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

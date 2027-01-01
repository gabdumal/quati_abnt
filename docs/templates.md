# Templates and metadata

Quati provides two independent templates: `article` and `academic_work`.
Both receive one complete `metadata_of_document` object during
`configure(metadata: ...)`. Configuration validates and binds the metadata
once; the returned `apply` function is used with `#show: apply`.

## Project layout

Each generated project has `main.typ`, `profile.typ`, `components.typ`,
`data/`, and `content/`. `profile.typ` configures the selected profile;
`components.typ` exposes its configured helpers; `data/data.typ` contains
document metadata; `content/` contains the pages and text.

## Define metadata

In `data/data.typ`, keep language-specific information together in
`metadata_of_document_by_language`. Every language entry contains its tag,
title, and abstract:

```typst
#let metadata_of_document_by_language = (
  main_language: (
    language: "pt-BR",
    document_title: (
      text: [Título],
      subtitle: none,
    ),
    abstract: (
      element_title: [RESUMO],
      body: [Texto do resumo.],
      keywords_title: [Palavras-chave],
      keywords: ("primeira palavra-chave", "segunda palavra-chave"),
    ),
  ),
  foreign_languages: (),
)
```

Define the remaining values as separate variables, then combine them at the
end of the file:

```typst
#let authors = (...)
#let year = [2026]

#let metadata_of_document = (
  ..metadata_of_document_by_language,
  authors: authors,
  year: year,
)
```

Both profiles require `authors` and `year`. The academic-work profile also
requires `advisors`, `examination_committee`, `organization`, `type_of_work`,
`address`, and `approval_date`; it accepts optional institution, department,
program, degree, degree topic, area of concentration, volume number, and
custom nature data. Each advisor record requires `is_co_advisor: true` or
`false`. The role is explicit and never inferred from array position.

For academic work, the aggregate additionally includes all the variables
defined in its `data/data.typ`, including `custom_nature`. Keep the complete
metadata object as the single source of truth for the template and page
components; pass language bundles only to components that operate on one
language.

Use `foreign_languages: ()` when an article has no translated title or
abstract. Academic work requires at least one foreign-language title-and-
abstract entry. Supported language tags use the form
`language[-Script][-REGION]`, for example `pt-BR`, `en`, and `zh-Hant-TW`.

## Configure a profile

In `profile.typ`:

```typst
#import "packages.typ": quati-abnt
#import "data/data.typ": metadata_of_document

#let profile = quati-abnt.article.configure(
  metadata: metadata_of_document,
  heading_emphasis: "larger",
)
#let apply = profile.apply
```

The academic-work call is the same, using
`quati-abnt.academic_work.configure(...)`. The main file applies the returned
transformation:

```typst
#import "profile.typ": apply
#show: apply
```

Use `profile.components` in `components.typ`. Academic work also returns
`profile.pages`, whose page functions are bound to the selected typography,
duplex mode, and logical first-page number.

## Profile options

Both profiles accept the following settings:

| Option | Default | Purpose |
| --- | --- | --- |
| `base_font_size` | `12pt` | The single default absolute text size. Other typography uses relative `em` values where appropriate. |
| `font_family_of_common_text` | Serif | Body text and most content. |
| `font_family_of_highlighted_text` | Sans serif | Main title, authors, headings, and designated academic-work pages. |
| `font_family_of_math_equations` | New Computer Modern Math | Native `math.equation` elements. |
| `font_family_of_math_text` | New Computer Modern | The custom `equation` component. |
| `font_family_of_monospaced_text` | Liberation Mono | Code and raw text. |
| `line_leading_of_body` | `0.65em` article; `0.975em` academic work | Distance between lines in a paragraph. |
| `paragraph_spacing_of_body` | `0.65em` article; `0.975em` academic work | Distance between paragraphs. |
| `heading_emphasis` | `"uppercase"` | `"uppercase"` or `"larger"`; the internal heading scale becomes `1` or `1.083333`. |
| `scale_of_margin_of_heading_block` | `1` article; `1.5` academic work | Spacing above and below headings, relative to the heading's own size. |
| `page_numbering_enabled` | `true` article; `false` academic work | Show page numbers in the header. |

Academic work additionally accepts:

- `print_on_both_sides: false`: use mirrored margins, alternating page-number
  alignment, and start primary sections on odd physical pages when enabled.
- `first_page_number: 1`: logical number assigned to the title page.

The `common_text` and `highlighted_text` roles choose typefaces, not sizes.
`heading_emphasis` controls heading size and capitalization independently.
Article titles remain ordinary text but use the visual style of a level-one
heading. These typographic choices are project conventions; see the
[standards map](project.md).

## Compose document content

Write the main text in `content/textual/main.typ`. Edit
`content/pre_textual.typ` and `content/post_textual.typ` for article opening,
abstracts, acknowledgments, glossary, appendices, and annexes.

Academic work composes its external and pre-textual pages in
`content/external.typ` and `content/pre_textual.typ`. Keep the optional pages
you need and remove the others. The existing page components should be
configured through `profile.pages`, not called as raw package functions.

For academic-work lists, keep abbreviations alphabetized and symbols in order
of first appearance in the text. The renderer aligns labels and descriptions
in two columns without inserting a dash. Figure and table lists preserve
document order and use an em dash between each designation and title.

## Figures, tables, and author-created sources

Wrap each native `figure()` in `illustration()` to add the source and optional
notes required by the ABNT presentation. The `width` argument is mandatory
and sets the shared width of the caption, visual content, source, and notes.
Use a length (`5cm`) or a relative width (`100%`); set images or other visual
content to `width: 100%` when they should fill that space.

```typst
#illustration(
  width: 80%,
  source: [Fonte consultada.],
  note: [Nota explicativa.],
)[
  #figure(
    image("figure.png", width: 100%),
    caption: [Legenda da ilustração.],
  )
]
```

When `source` is omitted or set to `auto`, the configured profile inserts
`elaboração própria` with the document year. Pass explicit content to identify
another source, or use `source: none` to omit the source line (although the
standard normally requires source identification). Notes are independent and
remain visible when the source is omitted. The profile's
`source_for_author_created_content()` helper accepts `year: none` to omit the
year or an explicit year to override the document metadata.

Figures are indivisible by default. To allow a long table, text, or multiline
code block to continue across pages, wrap the complete `illustration()` call
in `breakable()`:

```typst
#breakable[
  #illustration(width: 100%, source: [Fonte consultada.])[
    #figure(
      table(
        columns: 2,
        table.header([Ano], [Quantidade]),
        [2025], [18],
        [2026], [24],
      ),
      caption: [Dados por ano.],
    )
  ]
]
```

`breakable` makes principal figures in its scope breakable and keeps captions
above them with the first fragment. The content must provide natural page-break
opportunities: a single image or another indivisible object cannot be split.
The source and notes follow the final fragment and may continue onto the next
page when necessary.

To float a one-page composition, put `place` around the entire
`illustration()` call:

```typst
#place(auto, float: true)[
  #illustration(width: 80%, source: [Fonte consultada.])[
    #figure(
      image("figure.png", width: 100%),
      caption: [Legenda da ilustração.],
    )
  ]
]
```

`place` moves the caption, content, source, and notes together. Floating and
multi-page pagination are different choices; do not combine `place` with
`breakable` for the same illustration. The profile sets `place.clearance` to
match the active paragraph spacing.

## References and supporting data

Store references in `data/bibliography.bib`; cite them with their keys, such
as `@author:2024:work`. Put glossary, abbreviation, and symbol entries in
`data/glossary.typ`, and non-glossary terms in `data/terms.typ`. The
[bibliography and module guide](modules/README.md) describes reusable APIs and
their limits.

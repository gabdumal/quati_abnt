# quati-abnt

Compose documents according to ABNT standards.

The [0.3.0 design specification and M0–M7 roadmap](docs/design_0_3_0.md) are
preserved as the historical baseline. The redesign's current module contracts
are being documented under [`docs/modules/`](docs/modules/).

For local development and validation (without hosted CI or containers), see the
[development and testing guide](docs/development.md).

## Initialization

In order to create a new project using this template, you can either:

- select [this template](https://typst.app/universe/package/quati-abnt) on the Typst **web app**;

- or use the following command when running typst **locally**.

```bash
typst init @preview/quati-abnt:0.3.0
```

This will create two folders: `article`, intended for scientific papers, and `academic_work`, intended for dissertations, theses, and monographs.

```filesystem
.
├── article
│   └── main.typ
└── academic_work
    └── main.typ
```

Each folder contains a `main.typ` file, which is the entry point for the document.

If you do not intend on using one of the templates, you can **delete** the corresponding folder.

After that, select the `main.typ` file on the **desired template** to render the document.

## Reusable features

The package also exports reusable features independently of the `article` and
`academic_work` templates. The root import alias deliberately uses the package
name `quati-abnt`; internal module and function names retain the project's
`snake_case` convention. For example, a custom document or slide deck can use
the bibliography, editorial notes, footnotes, and the links module without applying
either document profile:

```typst
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let (apply_bibliography, cite_prose) = quati-abnt.bibliography.configure()
#show: apply_bibliography
#show: quati-abnt.footnotes.configure()
#show: quati-abnt.links.configure(
  color_of_links: blue
)

#let (editorial_note, todo_note) = quati-abnt.editorial_notes.configure(
  font_family: "Liberation Sans",
  display: true,
)

#editorial_note[Add a collaborator's comment here.]
#todo_note[Review the source on this slide.]
#footnote[An explanatory note can be used here.]
#bibliography("references.bib")
```

The templates compose these features with profile-specific formatting; they
are not prerequisites for using the modules independently. The current module
contracts are documented in [`docs/modules/`](docs/modules/):
[editorial notes](docs/modules/editorial_notes.md),
[footnotes](docs/modules/footnotes.md), [links](docs/modules/links.md), and
[bibliography](docs/modules/bibliography.md). Each reusable module exposes its
configuration through a `configure` function.

The bibliography configuration returns both the document transformer and the
prose-citation helper. Prose citations use the same key type and positional
convention as Typst's native `#cite`: pass one Typst label (not a string or an
array of keys). For example:

```typst
#let (apply_bibliography, cite_prose) = quati-abnt.bibliography.configure()
#show: apply_bibliography
#cite_prose(<source_key>, supplement: [p. 12])
```

On the `/packages.typ` file inside each template folder, you will find the importing of the `quati-abnt` package.

```typst
#import "@preview/quati-abnt:0.3.0" as quati-abnt
```

## Paper template

The `article` template is intended for scientific **papers**.

### Main file

To render the paper, select the `/main.typ` file.

This file initializes the template, offering options to configure it.

```typst
#import "data/data.typ": document_metadata

#let (apply_bibliography, cite_prose) = quati-abnt.bibliography.configure()
#show: apply_bibliography
#show: quati-abnt.links.configure(
  color_of_links: quati-abnt.links.style.color_of_links,
)
#show: it => quati-abnt.article.template(
  it,
  document_metadata: document_metadata,

  // Define the font family to be used on each context.
  // Defina a família tipográfica a ser utilizada em cada contexto.
  font_family_for_common_text: quati-abnt.common.style.font_family_serif,
  font_family_for_highlighted_text: quati-abnt.common.style.font_family_sans,
  font_family_for_math_text: quati-abnt.common.style.font_family_math,
  font_family_for_monospaced_text: quati-abnt.common.style.font_family_mono,

  // Define whether to use larger text as typographic highlight instead of uppercase.
  // Defina se deve ser utilizada uma fonte maior como destaque tipográfico em vez de caixa-alta.
  should_use_larger_text_instead_of_uppercase_to_highlight: false,

  // Define whether to count pages and place its numbers at the headers.
  // Defina se deve contar as páginas e exibir seus números nos cabeçalhos.
  should_number_pages: true,
)
#show: quati-abnt.footnotes.configure()
```

### Packages

Still on the root folder, you can include more Typst packages on the `/packages.typ` file.
This template depends on these packages, which are already re-exported to your project: `glossarium`.

### Components

You can define your own components on the `/components.typ` file.
We have already set some examples of editorial notes for you to edit.

The editorial-note module is configured there through
`quati-abnt.editorial_notes.configure`. Its `font_family` parameter is independent
of the document font family; omit it (or set it to `none`) to inherit the font
family from the note's surrounding context. The module does not set font size,
paragraph spacing, or other text-style properties. Set `display: false` in the
configuration to hide editorial notes in the final/print document.

```typst
#let (
  editorial_note,
  create_status_note,
  todo_note,
  progress_note,
  done_note,
  open_discussion_note,
  closed_discussion_note,
) = quati-abnt.editorial_notes.configure(
  font_family: none,
  display: true,
)

#let note_from_alice = (
  note: editorial_note,
  it,
) => {
  let color = oklch(80.43%, 0.1, 278.25deg)
  note(
    prefixes: (
      (
        body: "Alice",
        fill: color,
        stroke: color.saturate(25%),
      ),
    ),
    it,
  )
}
```

### Data

Define authors and `document_metadata` in `/data/data.typ`. The metadata is
organized by language: `main_language` contains the title and abstract in the
document's primary language, while `foreign_languages` is an ordered array of
the same language-bundle structure for each translation.

```typst
#let document_metadata = (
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
    (
      language: "es-ES",
      document_title: (
        text: [Guía de redacción],
        subtitle: [artículo científico],
      ),
      abstract: (
        element_title: [RESUMEN],
        body: [Texto del resumen en español.],
        keywords_title: [Palabras clave],
        keywords: ("primera palabra clave", "segunda palabra clave"),
      ),
    ),
  ),
)
```

Each language bundle contains exactly three top-level attributes: `language`,
`document_title`, and `abstract`. `document_title` contains `text` and an
optional `subtitle`; `abstract` contains `element_title`, `body`,
`keywords_title`, and a non-empty `keywords` array. Keeping the title and
abstract together guarantees that translated titles and abstracts use the
same language and follow the same order. Use `foreign_languages: ()` when
there are no translations.

Language tags use the supported form `language[-Script][-REGION]`: a two- or
three-letter language code, optionally followed by a four-letter script and/or
a two-letter ISO 3166-1 region code. Examples include `pt-BR`, `en`, and
`zh-Hant-TW`. Language tags are case-insensitive. Numeric regions, extensions,
variants, and private-use subtags are not currently supported. The package
applies each bundle's language to both its title and abstract, and uses the
main language for the document's base language and native title metadata.

For the article profile, NBR 6022:2018 requires the abstract in the document
language; foreign-language title-and-abstract bundles are optional. For the
academic-work profile, the UFJF manual requires the main-language abstract and
at least one foreign-language title-and-abstract bundle.

Then, include references in `/data/bibliography.bib`. Abbreviations, glossary
entries, and symbols can be defined in `/data/glossary.typ`; commonly used
terms that should not enter the glossary can be defined in `/data/terms.typ`.

### Pre-textual elements

The article's `/content/pre_textual.typ` composes the opening, foreign-language
titles, and abstracts from `document_metadata`. Edit `/data/data.typ` to add,
remove, translate, or reorder complete entries in `foreign_languages`; each
entry always contains both its translated title and matching abstract.

### Content

Finally, you can write the content of your paper on the `/content/textual/main.typ` file.

Feel free to create more files and folders to organize your content, if you want.
You can include those files on the `/content/textual/main.typ` file using the `#include` command.

```typst
#include "introduction.typ"
```

### Post-textual elements

On the `/content/post_textual.typ` file, you can set the appendices, annexes, and an acknowledgment section.
All of these elements are optional.

## Monograph template

The `academic_work` template is intended for **dissertations**, **theses**, and **monographs**.

The structure of this template is similar to the `article` template, but it has more pre-textual and post-textual elements.

This section only covers the differences between the two templates.

### Data

Define the same `document_metadata` structure described for the article
profile in `/data/data.typ`. The academic-work profile additionally requires:

authors; advisor(s); members of the examination committee; organization
(university); optional institution (faculty) and department; program or course;
type of work; degree; degree topic; optional concentration area; address; year;
and optional volume number and approval date.

For academic works, provide the main-language bundle and at least one
foreign-language bundle. Each foreign-language bundle supplies both the
translated title and its matching abstract; the title page displays the
foreign titles, while the cover and other repeated title locations use visual
copies of the main-language title.

If you prefer to write a custom nature paragraph, fill the `custom_nature`
field. In that case, the `program` and `degree` fields are ignored.

### Pre-textual elements

On the `/content/pre_textual.typ` file, you can write the contents of the errata page, the dedication page, the acknowledgments page, and the epigraph page.

All of these elements are optional.
If you do not want to include one of them, just remove the respective inclusion command.

The `/content/abstract.typ` file renders the main-language abstract followed by the foreign-language bundles in array order. Edit `/data/data.typ` to add or reorder complete bundles; each bundle contains its language, document title, and abstract content.

### Content

Finally, you can write the content of your work on the `/content/textual/main.typ` file.

Feel free to create more files and folders to organize your content, if you want.
You can include those files on the `/content/textual/main.typ` file using the `#include` command.

```typst
#include "introduction.typ"
```

An academic work is organized into sections, not chapters. A monograph commonly
organizes its main content into sections such as:

- introduction (_introdução_);
- theoretical foundation (_fundamentação teórica_);
- material and methods (_material e métodos_);
- results (_resultados_);
- final considerations (_considerações finais_).

### Post-textual elements

On the `/content/post_textual.typ` file, you can set the appendices and annexes.

## Instructions

You can learn about Typst and about this template by reading the **guide** accessed by <https://typst.gabdumal.com/>.

For a detailed guide to this template, see: <https://typst.gabdumal.com/scholar/>.

## API validation and multilingual text

Required named configuration arguments use a `none` signature sentinel and
fail explicitly when omitted or invalid. `none` is not a fallback value: it
exists so callers can use the argument by name, after which the function checks
whether a value is required and reports the exact argument or nested field.
Optional arguments retain defaults only where omission is supported, and every
supplied value is checked for its type, allowed values, and relevant constraints.
Nested dictionaries reject missing required fields and unknown keys instead of
silently ignoring misspellings. Typst content blocks use their idiomatic positional form.
Document `template` functions take the document as their first positional argument
(e.g. `quati-abnt.article.template(it, document_metadata: metadata)`). The
The `links.configure` and `footnotes.configure` functions return document
transformations and are used directly as show rules. `links.configure` defaults
to `quati-abnt.links.style.color_of_links`; pass `color_of_links: blue` to
override it. Footnote text size is relative to the text size of its containing
Typst flow, not necessarily a locally scoped style at the footnote call site.
Typst 0.15.1 applies an intrinsic 0.85em scale to footnote entries, which the
module compensates for before applying the shared smaller-text factor.
Standalone documents and presentations should establish their base text size at
the beginning of the flow; the module does not assume the ABNT 12 pt baseline.
Other component content blocks remain trailing content arguments (for example,
`#include_appendix(element_title: [...])[body]`).

Validation diagnostics use the form `Invalid argument <argument_path>: <reason>` followed by the
argument path and a concrete reason, such as a missing field, unsupported value,
or expected type. Valid examples are evaluated through their rendered PDFs;
intentional invalid-input examples are evaluated through their compiler
diagnostic artifacts. See `docs/development.md` for the artifact-validation workflow.

For translated titles and abstracts, add one complete object to
`document_metadata.foreign_languages`; do not maintain separate title and
abstract lists. The article opening and abstract components apply language
metadata and foreign-language emphasis automatically. Do not manually wrap
those values in `#emph`, `#text(lang: ...)`, or `#foreign_text`. The standalone `foreign_text` helper defaults to
`language_tag: "en-US"`; pass `language_tag: "pt-BR"` or another supported tag
when the passage uses a different language.

Validation helpers return `none` on success; components explicitly return validated values when needed. This avoids leaking strings or content into Typst's implicit code-block joins. Their behavior is exercised through compiled examples and inspected PDF or compiler-diagnostic artifacts, not source-pattern tests.

// Three foreign-language bundles; each bundles a title and its matching abstract.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let metadata_of_document = (
  main_language: (
    language: "pt-BR",
    document_title: (text: [Guia de redação], subtitle: none),
    abstract: (
      element_title: [RESUMO],
      body: [Este é o resumo em português.],
      keywords_title: [Palavras-chave],
      keywords: ("metadados", "Typst"),
    ),
  ),
  foreign_languages: (
    (
      language: "en-GB",
      document_title: (
        text: [Writing guide],
        subtitle: none,
      ),
      abstract: (
        element_title: [ABSTRACT],
        body: [This is the English abstract, listed first intentionally.],
        keywords_title: [Keywords],
        keywords: ("metadata", "Typst"),
      ),
    ),
    (
      language: "es-ES",
      document_title: (
        text: [Guía de redacción],
        subtitle: none,
      ),
      abstract: (
        element_title: [RESUMEN],
        body: [Este es el resumen en español.],
        keywords_title: [Palabras clave],
        keywords: ("metadatos", "Typst"),
      ),
    ),
    (
      language: "zh-Hant-TW",
      document_title: (
        text: [寫作指南],
        subtitle: none,
      ),
      abstract: (
        element_title: [摘要],
        body: [這是繁體中文摘要。],
        keywords_title: [關鍵詞],
        keywords: ("中繼資料", "Typst"),
      ),
    ),
  ),
)

#show: it => quati-abnt.article.template(
  it,
  metadata: metadata_of_document,
  page_numbering_enabled: false,
)

#quati-abnt.article.components.include_opening_for_article(
  authors: (
    (
      first_name: [Ada],
      middle_name: none,
      last_name: [Lovelace],
      curriculum: [E-mail: #link("mailto:ada@example.invalid").],
    ),
  ),
  metadata: metadata_of_document,
)
#quati-abnt.article.components.include_abstracts_for_article(metadata: metadata_of_document)
#outline()

= Seção principal
Texto de exemplo.

== Subseção
Mais texto de exemplo.

// Three translated titles and three abstracts, intentionally ordered differently.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let document_metadata = (
  main_title: (
    language: "pt-BR",
    text: [Guia de redação],
    subtitle: none,
  ),
  translated_titles: (
    (
      language: "es-ES",
      text: [Guía de redacción],
      subtitle: none,
    ),
    (
      language: "en-GB",
      text: [Writing guide],
      subtitle: none,
    ),
    (
      language: "zh-Hant-TW",
      text: [寫作指南],
      subtitle: none,
    ),
  ),
  abstracts: (
    (
      language: "en-GB",
      element_title: [ABSTRACT],
      body: [This is the English abstract, listed first intentionally.],
      keywords_title: [Keywords],
      keywords: ("metadata", "Typst"),
    ),
    (
      language: "pt-BR",
      element_title: [RESUMO],
      body: [Este é o resumo em português, embora não seja o primeiro item.],
      keywords_title: [Palavras-chave],
      keywords: ("metadados", "Typst"),
    ),
    (
      language: "es-ES",
      element_title: [RESUMEN],
      body: [Este es el resumen en español.],
      keywords_title: [Palabras clave],
      keywords: ("metadatos", "Typst"),
    ),
  ),
)

#show: it => quati-abnt.article.template(
  it,
  document_metadata: document_metadata,
  should_number_pages: false,
)

// The template emits the one semantic title; this helper is a visual copy.
#quati-abnt.article.components.include_opening(
  authors: (
    (
      first_name: [Ada],
      middle_name: none,
      last_name: [Lovelace],
      curriculum: [E-mail: #link("mailto:ada@example.invalid").],
    ),
  ),
  document_metadata: document_metadata,
)
#quati-abnt.article.components.include_abstracts(document_metadata: document_metadata)
#outline()

= Seção principal
Texto de exemplo.

== Subseção
Mais texto de exemplo.

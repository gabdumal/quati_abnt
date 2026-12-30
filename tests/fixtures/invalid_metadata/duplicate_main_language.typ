// This fixture is expected to fail because a foreign-language bundle duplicates the main language.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let metadata_of_document = (
  main_language: (
    language: "pt-BR",
    document_title: (text: [Título principal], subtitle: none),
    abstract: (
      element_title: [RESUMO],
      body: [Resumo principal.],
      keywords_title: [Palavras-chave],
      keywords: ("teste",),
    ),
  ),
  foreign_languages: (
    (
      language: "pt-br",
      document_title: (text: [Título duplicado], subtitle: none),
      abstract: (
        element_title: [RESUMO],
        body: [Resumo duplicado.],
        keywords_title: [Palavras-chave],
        keywords: ("teste",),
      ),
    ),
  ),
)

#show: it => quati-abnt.article.template(
  it,
  metadata: metadata_of_document,
  page_numbering_enabled: false,
)

#title()

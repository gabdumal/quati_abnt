// This fixture is expected to fail because two foreign-language bundles duplicate each other.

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
      language: "en-US",
      document_title: (text: [English title], subtitle: none),
      abstract: (
        element_title: [ABSTRACT],
        body: [English abstract.],
        keywords_title: [Keywords],
        keywords: ("test",),
      ),
    ),
    (
      language: "EN-us",
      document_title: (text: [Duplicate English title], subtitle: none),
      abstract: (
        element_title: [ABSTRACT],
        body: [Duplicate English abstract.],
        keywords_title: [Keywords],
        keywords: ("test",),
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

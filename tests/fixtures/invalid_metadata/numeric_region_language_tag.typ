// This fixture is expected to fail metadata validation.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let metadata_of_document = (
  main_language: (
    language: "en-419",
    document_title: (
      text: [Título de teste],
      subtitle: none,
    ),
    abstract: (
      element_title: [RESUMO],
      body: [Resumo de teste.],
      keywords_title: [Palavras-chave],
      keywords: ("teste",),
    ),
  ),
  foreign_languages: (),
)
#show: it => quati-abnt.article.template(
  it,
  metadata: metadata_of_document,
  page_numbering_enabled: false,
)

#title()

// This fixture is expected to fail metadata validation.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let document_metadata = (
  main_language: (
    language: "pt-BR-x",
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
  foreign_languages: (
  ),
)
#show: it => quati-abnt.article.template(
  it,
  document_metadata: document_metadata,
  should_number_pages: false,
)

#title()

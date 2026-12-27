// This fixture is expected to fail metadata validation.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let document_metadata = (
  main_title: (
    language: "pt-BR",
    text: [Título de teste],
    subtitle: none,
  ),
  translated_titles: (),
  abstracts: (
    (
      language: "pt-BR",
      element_title: [RESUMO],
      body: [Resumo de teste.],
      keywords_title: [Palavras-chave],
      keywords: ("teste",),
    ),
    (
      language: "PT-br",
      element_title: [RESUMO 2],
      body: [Outro resumo.],
      keywords_title: [Palavras-chave],
      keywords: ("teste",),
    ),
  ),
)
#show: it => quati-abnt.article.template(
  it,
  document_metadata: document_metadata,
  should_number_pages: false,
)

#title()

// This fixture is expected to fail metadata validation.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let document_metadata = (
  main_title: (
    language: "pt-BR",
    text: [Título de teste],
    subtitle: none,
  ),
  translated_titles: (
    (language: "en-US", text: [Title one], subtitle: none),
    (language: "EN-us", text: [Title two], subtitle: none),
  ),
  abstracts: ((
      language: "pt-BR",
      element_title: [RESUMO],
      body: [Resumo de teste.],
      keywords_title: [Palavras-chave],
      keywords: ("teste",),
    ),,),
)
#show: it => quati-abnt.article.template(
  it,
  document_metadata: document_metadata,
  should_number_pages: false,
)

#title()

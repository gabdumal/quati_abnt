// One main title, no translated titles, and one abstract in the main language.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let document_metadata = (
  main_title: (
    language: "pt-BR",
    text: [Título principal],
    subtitle: none,
  ),
  translated_titles: (),
  abstracts: (
    (
      language: "pt-BR",
      element_title: [RESUMO],
      body: [Resumo de teste com um único parágrafo.],
      keywords_title: [Palavras-chave],
      keywords: ("teste", "metadados"),
    ),
  ),
)

#show: it => quati-abnt.article.template(
  it,
  document_metadata: document_metadata,
  should_number_pages: false,
)

#quati-abnt.article.components.include_opening(
  authors: (
    (
      first_name: [Grace],
      middle_name: none,
      last_name: [Hopper],
      curriculum: [E-mail: #link("mailto:grace@example.invalid").],
    ),
  ),
  document_metadata: document_metadata,
)
#quati-abnt.article.components.include_abstracts(document_metadata: document_metadata)

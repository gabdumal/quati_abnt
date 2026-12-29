// One main-language bundle and no foreign-language bundles.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let metadata_of_document = (
  main_language: (
    language: "pt-BR",
    document_title: (text: [Título principal], subtitle: none),
    abstract: (
      element_title: [RESUMO],
      body: [Resumo de teste com um único parágrafo.],
      keywords_title: [Palavras-chave],
      keywords: ("teste", "metadados"),
    ),
  ),
  foreign_languages: (),
)

#show: it => quati-abnt.article.template(
  it,
  metadata: metadata_of_document,
  page_numbering_enabled: false,
)

#quati-abnt.article.components.include_opening_for_article(
  authors: (
    (
      first_name: [Grace],
      middle_name: none,
      last_name: [Hopper],
      curriculum: [E-mail: #link("mailto:grace@example.invalid").],
    ),
  ),
  metadata: metadata_of_document,
)
#quati-abnt.article.components.include_abstracts_for_article(metadata: metadata_of_document)

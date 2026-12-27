#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let metadata = (
  main_title: (language: "pt-BR", text: [Título], subtitle: none),
  translated_titles: (),
  abstracts: (
    (
      language: "pt-BR",
      element_title: [RESUMO],
      body: [Resumo.],
      keywords_title: [Palavras-chave],
      keywords: ("Typst",),
    ),
  ),
)

#quati-abnt.article.components.include_opening(document_metadata: metadata)

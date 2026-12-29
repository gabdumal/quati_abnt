#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let main_language = (
  language: "pt-BR",
  document_title: (text: [A valid title], subtitle: none),
  abstract: (
    element_title: [RESUMO],
    body: [A valid abstract.],
    keywords_title: [Palavras-chave],
    keywords: ("Typst",),
  ),
)

#quati-abnt.common.components.print_title_for_document(
  metadata_of_title: main_language,
  metadata_of_main_language: main_language,
  bold: "bold",
)

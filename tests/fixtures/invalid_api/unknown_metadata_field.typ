#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let metadata = (
  main_language: (
    language: "pt-BR",
    document_title: (text: [Título], subtitle: none),
    abstract: (element_title: [RESUMO], body: [Resumo.], keywords_title: [Palavras-chave], keywords: ("Typst",)),
  ),
  foreign_languages: (),
  foreign_languags: (),
)

#quati-abnt.article.template([Body], document_metadata: metadata)

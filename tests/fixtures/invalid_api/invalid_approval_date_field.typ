#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let metadata = (
  main_title: (language: "pt-BR", text: [Título], subtitle: none),
  translated_titles: (),
  abstracts: (
    (language: "pt-BR", element_title: [RESUMO], body: [Resumo.], keywords_title: [Palavras-chave], keywords: ("Typst",)),
    (language: "en-US", element_title: [ABSTRACT], body: [Abstract.], keywords_title: [Keywords], keywords: ("Typst",)),
  ),
)

#quati-abnt.academic_work.pages.include_approval_page(
  authors: ((first_name: [Ana], last_name: [Silva], gender: "f"),),
  document_metadata: metadata,
  organization: (name: [Universidade], gender: "f"),
  type_of_work: (gender: "f"),
  advisors: ((first_name: [Maria], last_name: [Souza], gender: "f", prefix: [Prof.]),),
  examination_committee: (),
  address: [Cidade],
  year: [2026],
  custom_nature: [Natureza do trabalho.],
  approval_date: (day: [01], month: [janeiro], year: [2026], yeer: [typo]),
)

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let metadata = (
  main_language: (
    language: "pt-BR",
    document_title: (text: [Título], subtitle: none),
    abstract: (element_title: [RESUMO], body: [Resumo.], keywords_title: [Palavras-chave], keywords: ("Typst",)),
  ),
  foreign_languages: (
    (
      language: "en-US",
      document_title: (text: [Title], subtitle: none),
      abstract: (element_title: [ABSTRACT], body: [Abstract.], keywords_title: [Keywords], keywords: ("Typst",)),
    ),
  ),
)

#quati-abnt.academic_work.pages.include_page_for_approval(
  authors: ((first_name: [Ana], last_name: [Silva], gender: "f"),),
  metadata: metadata,
  organization: (name: [Universidade], gender: "f"),
  type_of_work: (gender: "f"),
  advisors: ((first_name: [Maria], last_name: [Souza], gender: "f", prefix: [Prof.]),),
  examination_committee: (),
  publication_address: [Cidade],
  publication_year: [2026],
  custom_nature: [Natureza do trabalho.],
  approval_date: (day: [01], month: [janeiro], publication_year: [2026], yeer: [typo]),
)

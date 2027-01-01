// # Article Metadata. Metadados para Artigo.


// Language tags use the supported language[-Script][-REGION] form, e.g. pt-BR or en-US.
#let metadata_of_document_by_language = (
  main_language: (
    language: "pt-BR",
    document_title: (
      text: [Guia de redação],
      subtitle: [artigo científico],
    ),
    abstract: (
      element_title: [Resumo],
      body: [
        Este exemplo apresenta o uso do `quati-abnt`, modelo de artigo para o Typst segundo as Normas Brasileiras (NBRs) da Associação Brasileira de Normas Técnicas (ABNT).
      ],
      keywords_title: [Palavras-chave],
      keywords: ("modelo", "artigo", "ABNT", "Typst"),
    ),
  ),
  foreign_languages: (
    (
      language: "en-US",
      document_title: (
        text: [Writing guide],
        subtitle: [scientific paper],
      ),
      abstract: (
        element_title: [Abstract],
        body: [
          This example presents the use of the `quati-abnt`, a paper template for Typst according to the Brazilian Norms (NBRs) from the Brazilian Association of Technical Norms (ABNT).
        ],
        keywords_title: [Keywords],
        keywords: ("template", "paper", "ABNT", "Typst"),
      ),
    ),
  ),
)


// Authors — required.
// Autores — obrigatório.
#let authors = (
  (
    first_name: [Gabriel],
    middle_name: none,
    last_name: [Malosto],
    gender: "m",
    curriculum: [
      Universidade Federal de Juiz de Fora, Mestrando em Ciência da Computação, PPGCC.
      E-mail: #link("mailto:professional@gabdumal.com").
    ],
  ),
  (
    first_name: [Alice],
    middle_name: [de Exemplo],
    last_name: [Almeida],
    gender: "f",
    curriculum: [
      Universidade de Exemplo, Mestre em Preenchimento de Espaços.
      E-mail: #link("mailto:alice@email.com").
    ],
  ),
)

// Publication year — required. The year used in author-created source statements.
// Ano de publicação — obrigatório. O ano usado nas indicações de fonte de conteúdo autoral.
#let year = {
  [2026]
}

// Complete document metadata.
#let metadata_of_document = (
  ..metadata_of_document_by_language,
  authors: authors,
  year: year,
)

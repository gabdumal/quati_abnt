// # Article metadata. Metadados para artigo.
// This file contains metadata for an article.
// For the optional fields, you can leave them empty or comment the square brackets.

// Document metadata — title and abstracts are kept together and ordered independently.
// Language tags use the supported BCP 47 subset language[-Script][-REGION], for example pt-BR or en-US.
#let document_metadata = (
  main_title: (
    language: "pt-BR",
    text: [Guia de redação],
    subtitle: [artigo científico],
  ),
  translated_titles: (
    (
      language: "en-US",
      text: emph[Writing guide],
      subtitle: emph[scientific paper],
    ),
  ),
  abstracts: (
    (
      language: "pt-BR",
      element_title: [RESUMO],
      body: [
        Este exemplo apresenta o uso do `quati-abnt`, modelo de artigo para o Typst segundo as Normas Brasileiras (NBRs) da Associação Brasileira de Normas Técnicas (ABNT).
      ],
      keywords_title: [Palavras-chave],
      keywords: ("modelo", "artigo", "ABNT", "Typst"),
    ),
    (
      language: "en-US",
      element_title: [ABSTRACT],
      body: [
        This example presents the use of the `quati-abnt`, a paper template for Typst according to the Brazilian Norms (NBRs) from the Brazilian Association of Technical Norms (ABNT).
      ],
      keywords_title: [Keywords],
      keywords: ("template", "paper", "ABNT", "Typst"),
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

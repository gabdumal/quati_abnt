// # Glossary. Glossário.

#import "../components.typ": *


// ## Abbreviations. Abreviaturas.

#let abbreviation_entries = (
  (
    key: "abnt",
    short: "ABNT",
    long: "Associação Brasileira de Normas Técnicas",
    group: "Normatização",
  ),
  (
    key: "nbr",
    short: "NBR",
    plural: "NBRs",
    long: "Norma Brasileira",
    longplural: "Normas Brasileiras",
    group: "Normatização",
  ),
)


// ## Glossary. Glossário.

#let glossary_entries = (
  (
    key: "rn",
    short: "rede neural",
    plural: "redes neurais",
    custom: foreign_language[neural network],
    description: [Em inglês, #foreign_language[neural network].
      Modelo computacional composto por camadas de unidades interligadas que aprendem padrões em dados por meio de ajustes de pesos @li:2022:survey_convolutional_neural_networks.],
    group: "Computação",
  ),
)


// ## Symbols. Símbolos.

#let symbol_entries = ()


// ## Group entries. Agrupamento das entradas.

#let all_glossary_entries = (
  ..abbreviation_entries,
  ..glossary_entries,
  ..symbol_entries,
)

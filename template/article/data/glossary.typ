// # Glossary. Glossário.

#import "../components.typ": *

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

#let term_entries = (
  (
    key: "rn",
    short: "rede neural",
    plural: "redes neurais",
    custom: format_text_for_foreign_language[neural network],
    description: [Em inglês, #format_text_for_foreign_language[neural network]. Modelo computacional composto por camadas de unidades interligadas que aprendem padrões em dados por meio de ajustes de pesos @li:2022:survey_convolutional_neural_networks.],
    group: "Computação",
  ),
)

#let symbol_entries = ()


#let all_glossary_entries = (
  ..abbreviation_entries,
  ..term_entries,
  ..symbol_entries,
)

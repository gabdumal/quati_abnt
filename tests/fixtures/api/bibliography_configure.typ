// # Bibliography Configure API. API de configuração de referências.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let (apply_bibliography, cite_prose) = quati-abnt.bibliography.configure(
  element_title: [API bibliography title],
)
#show: apply_bibliography

= Configured bibliography API

A parenthetical citation: @typst_manual.

A narrative citation: #cite_prose(<typst_manual>, supplement: [p. 12]).

#bibliography("../references.bib")

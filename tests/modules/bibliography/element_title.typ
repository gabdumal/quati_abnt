// # Bibliography Element Title. Título da lista de referências.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let (apply_bibliography, cite_prose) = quati-abnt.bibliography.configure(
  element_title: [Works consulted],
)
#show: apply_bibliography

#set page(paper: "a4", margin: 2cm)

= Custom bibliography title

A parenthetical citation: @typst_manual.

A narrative citation: #cite_prose(<typst_manual>, supplement: [p. 12]).

#bibliography("../../fixtures/references.bib")

// # Reference List Title. Título da lista de referências.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let (apply_bibliography_to_document, cite_in_prose) = quati-abnt.bibliography.configure(
  title: [Obras consultadas],
)
#show: apply_bibliography_to_document

#set page(paper: "a4", margin: 2cm)
#set text(lang: "pt", region: "BR")

= Título personalizado da lista de referências

Citação entre parênteses: #cite(<typst:2026:documentation>).

Citação em forma narrativa: #cite_in_prose(<typst:2026:documentation>, supplement: [p.
  12]).

#bibliography("../../fixtures/references.bib")

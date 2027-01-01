// # Reference List Title. Título da lista de referências.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let quati_abnt_bibliography = quati-abnt.bibliography.configure(title: [Obras consultadas])
#show: quati_abnt_bibliography.apply
#let cite_in_prose = quati_abnt_bibliography.components.cite_in_prose

#set page(paper: "a4", margin: 2cm)
#set text(lang: "pt", region: "BR")

= Título personalizado da lista de referências

Citação entre parênteses: #cite(<typst:2026:documentation>).

Citação em forma narrativa: #cite_in_prose(<typst:2026:documentation>, supplement: [p.
  12]).

#bibliography("../../fixtures/references.bib")

// # Bibliography Configure API. API de configuração de referências.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let (apply_bibliography, cite_prose) = quati-abnt.bibliography.configure(
  element_title: [API bibliography title],
)
#show: apply_bibliography
#set text(lang: "pt", region: "BR")

= Configured bibliography API

A parenthetical citation: #cite(<typst:2026:documentation>).

A narrative citation: #cite_prose(<typst:2026:documentation>, supplement: [p. 12]).

#bibliography("../references.bib")

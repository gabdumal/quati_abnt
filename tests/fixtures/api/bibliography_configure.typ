// # Bibliography Configure API. API de configuração de referências.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let (apply_bibliography_to_document, cite_in_prose) = quati-abnt.bibliography.configure(
  title: [API bibliography title],
)
#show: apply_bibliography_to_document
#set text(lang: "pt", region: "BR")

= Configured bibliography API

A parenthetical citation: #cite(<typst:2026:documentation>).

A narrative citation: #cite_in_prose(<typst:2026:documentation>, supplement_of_citation: [p.
  12]).

#bibliography("../references.bib")

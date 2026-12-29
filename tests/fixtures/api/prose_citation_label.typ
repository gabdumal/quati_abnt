#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let (apply_bibliography_to_document, cite_in_prose) = quati-abnt.bibliography.configure()
#show: apply_bibliography_to_document
#set text(lang: "pt", region: "BR")

This is a prose citation #cite_in_prose(<typst:2026:documentation>, supplement_of_citation: [p.
  1]).
Native labels with punctuation are supported directly: #cite_in_prose(<typst:2026:documentation>).

#bibliography("../references.bib")

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let (apply_bibliography, cite_prose) = quati-abnt.bibliography.configure()
#show: apply_bibliography
#set text(lang: "pt", region: "BR")

This is a prose citation #cite_prose(<typst:2026:documentation>, supplement: [p. 1]).
Native labels with punctuation are supported directly: #cite_prose(<typst:2026:documentation>).

#bibliography("../references.bib")

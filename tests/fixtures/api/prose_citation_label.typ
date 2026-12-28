#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let (apply_bibliography, cite_prose) = quati-abnt.bibliography.configure()
#show: apply_bibliography

This is a prose citation #cite_prose(<typst_manual>, supplement: [p. 1]).
A label constructed explicitly is also supported: #cite_prose(label("typst_manual")).

#bibliography("../references.bib")

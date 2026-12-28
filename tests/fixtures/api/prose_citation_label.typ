#import "@preview/quati-abnt:0.3.0" as quati-abnt

#show: it => quati-abnt.bibliography.template(it)

This is a prose citation #quati-abnt.bibliography.cite_prose(<typst_manual>, supplement: [p. 1]).
A label constructed explicitly is also supported: #quati-abnt.bibliography.cite_prose(label("typst_manual")).

#bibliography("../references.bib")

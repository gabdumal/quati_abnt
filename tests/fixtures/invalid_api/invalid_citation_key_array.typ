#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let (apply_bibliography_to_document, cite_in_prose) = quati-abnt.bibliography.configure()
#cite_in_prose((<typst:2026:documentation>, <another_key>))

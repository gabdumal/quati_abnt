#import "@preview/quati-abnt:0.3.0" as quati-abnt

// Unknown named parameters are rejected by Typst's function signature.
#let invalid_notes = quati-abnt.editorial_notes.configure(show_notes: false)

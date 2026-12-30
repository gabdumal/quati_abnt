// # Invalid Bibliography Element Title. Título inválido da lista de referências.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let (apply_bibliography_to_document, cite_in_prose) = quati-abnt.bibliography.configure(
  title: 42,
)

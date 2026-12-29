// # Supplementary material labels. Identificação de apêndices e anexos.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")

#heading(
  level: 1,
  numbering: none,
  outlined: false,
  bookmarked: false,
)[Título de controle]
Conteúdo de controle.

#quati-abnt.common.components.include_appendix(title: [Instrumento de coleta], label: <apêndice:instrumento>)[
  Conteúdo do apêndice.
]

#quati-abnt.common.components.include_annex(title: [Documento de referência], label: <anexo:documento>)[
  Conteúdo do anexo.
]

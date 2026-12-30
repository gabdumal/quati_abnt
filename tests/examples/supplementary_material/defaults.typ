// # Supplementary material defaults. Padrões de material suplementar.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(paper: "a4", margin: 2cm)
#set text(
  font: "Liberation Serif",
  size: 12pt,
  lang: "pt",
  region: "BR",
  top-edge: 0.8em,
  bottom-edge: -0.2em,
)
#set par(leading: 0.5em, spacing: 0.5em)
#set heading(numbering: "1.1")

= Conteúdo principal

Este exemplo demonstra o módulo independente em um fluxo tipográfico simples.

#quati-abnt.supplementary_material.include_appendix(
  title: [Instrumento de coleta],
  label: <apêndice:instrumento>,
)[Conteúdo do primeiro apêndice.]

#quati-abnt.supplementary_material.include_appendix(
  title: [Questionário complementar],
  label: <apêndice:questionário>,
)[Conteúdo do segundo apêndice.]

#quati-abnt.supplementary_material.include_annex(
  title: [Documento de referência],
  label: <anexo:documento>,
)[Conteúdo do primeiro anexo.]

#quati-abnt.supplementary_material.include_annex(
  title: [Norma consultada],
  label: <anexo:norma>,
)[Conteúdo do segundo anexo.]

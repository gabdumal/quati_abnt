// # Supplementary material in academic work. Material suplementar em trabalho acadêmico.

#import "@preview/quati-abnt:0.3.0" as quati-abnt
#import "../../../template/academic_work/data/data.typ": metadata_of_document

#let profile = quati-abnt.academic_work.configure(
  print_on_both_sides: true,
)
#show: profile.template(metadata: metadata_of_document)

= Conteúdo principal

Este exemplo verifica a apresentação de material suplementar sob o perfil de trabalho acadêmico.

#quati-abnt.supplementary_material.include_appendix(
  title: [Instrumento de coleta],
  label: <apêndice:instrumento>,
)[Conteúdo do apêndice.]

#quati-abnt.supplementary_material.include_annex(
  title: [Documento longo de referência],
  label: <anexo:documento_longo>,
)[
  Conteúdo do anexo.
  #lorem(500)
]

#quati-abnt.supplementary_material.include_annex(
  title: [Documento de referência],
  label: <anexo:documento>,
)[Conteúdo do anexo.]

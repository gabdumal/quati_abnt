// # Supplementary material in an article. Material suplementar em artigo.

#import "@preview/quati-abnt:0.3.0" as quati-abnt
#import "../../../template/article/data/data.typ": metadata_of_document

#let article_template = quati-abnt.article.configure(
  metadata: metadata_of_document,
)
#show: article_template.apply

= Conteúdo principal

Este exemplo verifica a apresentação de material suplementar sob o perfil de artigo.

#quati-abnt.supplementary_material.include_appendix(
  title: [Instrumento de coleta],
  label: <apêndice:instrumento>,
)[Conteúdo do apêndice.]

#quati-abnt.supplementary_material.include_annex(
  title: [Documento de referência],
  label: <anexo:documento>,
)[Conteúdo do anexo.]

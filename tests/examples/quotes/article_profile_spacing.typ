// # Block Quote Spacing in the Article Profile. Espaçamento de Citações em Bloco no Perfil de Artigo.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let metadata_of_document = (
  main_language: (
    language: "pt-BR",
    document_title: (text: [Demonstração de espaçamento], subtitle: none),
    abstract: (
      element_title: [RESUMO],
      body: [Documento de demonstração dos espaçamentos do perfil de artigo.],
      keywords_title: [Palavras-chave],
      keywords: ("tipografia", "citações"),
    ),
  ),
  foreign_languages: (),
)

#show: it => quati-abnt.article.template(
  it,
  metadata: metadata_of_document,
  highlight_heading_with_larger_text: true,
  page_numbering_enabled: false,
)

#set page(paper: "a4")

Um parágrafo em texto comum, com fonte de 12 pt e entrelinha simples.

O próximo parágrafo comum deve manter entre parágrafos o mesmo espaçamento da entrelinha simples.

Este segundo parágrafo deve manter o tamanho de 12 pt e a entrelinha definida
pelo perfil.
A citação seguinte deve ficar separada dele por um espaço simples calculado a
partir do tamanho do texto comum.

#quote(block: true)[
  Esta citação direta extensa demonstra a composição de um bloco com fonte
  menor que a do texto comum.
  A entrelinha simples continua calculada a partir
  do tamanho de 12 pt do fluxo externo, e não do tamanho reduzido aplicado à
  citação.
  O afastamento depois do bloco deve herdar o espaçamento entre parágrafos
  do texto comum do artigo.
]

O parágrafo após a citação deve recuperar o estilo do texto comum e manter entre
parágrafos o mesmo espaçamento da entrelinha simples.

= Primeiro título com destaque por tamanho maior

#quote(block: true)[
  Esta citação aparece imediatamente após o título da
  seção.
  O espaço entre o título e o bloco deve ser governado pela margem inferior
  do título, calculada com o tamanho tipográfico maior (13 pt), que prevalece
  sobre a margem superior da citação.
]

O texto seguinte deve retornar ao tamanho de 12 pt e à entrelinha do corpo.

#quote(block: true)[
  #lorem(50)
]

= Segundo título com destaque por tamanho maior

#quote(block: true)[
  #lorem(50)
]

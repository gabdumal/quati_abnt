// # Block Quote Spacing in the Article Profile. Espaçamento de Citações em Bloco no Perfil de Artigo.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let document_metadata = (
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
  document_metadata: document_metadata,
  should_use_larger_text_instead_of_uppercase_to_highlight: true,
  should_number_pages: false,
)

#set page(paper: "a4")

Um parágrafo em texto comum, com fonte de 12 pt e entrelinha de 1,5.
O
próximo parágrafo comum permite conferir o espaço de 1,5 em entre parágrafos.

Este segundo parágrafo deve manter o tamanho de 12 pt e a entrelinha definida
pelo perfil.
A citação seguinte deve ficar separada dele por uma entrelinha
simples calculada a partir do tamanho do texto comum (12 pt).

#quote(block: true)[
  Esta citação direta extensa demonstra a composição de um bloco com fonte
  menor que a do texto comum.
  A entrelinha simples continua calculada a partir
  do tamanho de 12 pt do fluxo externo, e não do tamanho reduzido aplicado à
  citação.
  O espaço depois do bloco também corresponde a uma entrelinha simples
  calculada a partir dos 12 pt do texto comum.
]

O parágrafo após a citação deve recuperar o estilo do texto comum e manter o
espaçamento determinado pela entrelinha simples do corpo (12 pt).

= Primeiro título com destaque por tamanho maior

#quote(block: true)[
  Esta segunda citação aparece imediatamente após o texto introdutório da
  seção.
  O espaço entre o título e o bloco deve ser governado pela margem inferior
  do título, calculada com o tamanho tipográfico maior (13 pt), e não pela
  margem simples do bloco de citação.
]

O texto seguinte deve retornar ao tamanho de 12 pt e à entrelinha do corpo.

#quote(block: true)[
  Esta segunda citação aparece imediatamente após o texto introdutório da
  seção.
  O espaço entre o título e o bloco deve ser governado pela margem inferior
  do título, calculada com o tamanho tipográfico maior (13 pt), e não pela
  margem simples do bloco de citação.
]

= Segundo título com destaque por tamanho maior

#quote(block: true)[
  Esta segunda citação aparece imediatamente após o texto introdutório da
  seção.
  O espaço entre o título e o bloco deve ser governado pela margem inferior
  do título, calculada com o tamanho tipográfico maior (13 pt), e não pela
  margem simples do bloco de citação.
]

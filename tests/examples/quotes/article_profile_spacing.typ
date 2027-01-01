// # Block Quote Spacing in the Article Profile. Espaçamento de Citações em Bloco no Perfil de Artigo.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let metadata_of_document_by_language = (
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

#let authors = (
  (
    first_name: [Autor],
    last_name: [Exemplo],
    curriculum: [Afiliação institucional.],
  ),
)

#let year = [2026]

#let metadata_of_document = (
  ..metadata_of_document_by_language,
  authors: authors,
  year: year,
)

#let quati_abnt_quotes = quati-abnt.quotes.configure()
#show: quati_abnt_quotes.apply
#let article_template = quati-abnt.article.configure(
  metadata: metadata_of_document,
  heading_emphasis: "larger",
  page_numbering_enabled: false,
)
#show: article_template.apply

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
  A entrelinha simples é calculada a partir do tamanho reduzido aplicado à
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
  O espaço entre o título e o bloco deve herdar o espaçamento entre parágrafos
  do perfil de artigo, sem impor uma margem baseada no tamanho do título.
]

O texto seguinte deve retornar ao tamanho de 12 pt e à entrelinha do corpo.

#quote(block: true)[
  #lorem(50)
]

= Segundo título com destaque por tamanho maior

#quote(block: true)[
  #lorem(50)
]

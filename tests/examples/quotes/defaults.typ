// # Quotation Formatting. Formatação de citações.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let quati_abnt_quotes = quati-abnt.quotes.configure()
#show: quati_abnt_quotes.apply

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")
// These context values intentionally differ from the ABNT profile to illustrate that block quotations do not change the formatting of surrounding paragraphs.
#set par(first-line-indent: 1.25cm, leading: 0.75em, spacing: 0.75em)

= Citações Diretas

Uma citação curta permanece no parágrafo: #quote[as palavras citadas aparecem
  no texto e recebem as aspas correspondentes ao idioma do documento].
O
parágrafo mantém seu recuo de primeira linha e as definições de entrelinha e
espaçamento do documento.

Uma citação direta com mais de três linhas é apresentada em bloco:

#quote(
  block: true,
  attribution: [(Sobrenome, 2023, p.
    12).],
)[
  Uma citação direta com mais de três linhas deve ser apresentada em bloco,
  com recuo à esquerda de quatro centímetros, fonte menor que a do texto
  principal e espaçamento simples.
  Não se utilizam aspas para delimitar o
  bloco.
  Este trecho é propositalmente extenso para ocupar várias linhas
  impressas e permitir a inspeção visual da formatação.
]

O parágrafo após a citação em bloco deve recuperar o tamanho de fonte, o recuo
de primeira linha e as definições de entrelinha e espaçamento do documento.

#quote(
  block: true,
)[
  #lorem(50)
]

= Título em fonte maior

#quote(
  block: true,
)[
  #lorem(50)
]

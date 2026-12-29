// # Quotes and Explanatory Notes. Citações e notas explicativas.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#show: quati-abnt.links.configure()
#show: quati-abnt.footnotes.configure()
#show: quati-abnt.quotes.configure()

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")
// Estilo de parágrafo de teste, deliberadamente explícito, para verificar se a formatação da citação longa não interfere no fluxo de texto ao redor.
#set par(first-line-indent: 1.25cm, leading: 0.75em, spacing: 1.5em)

= Citações e notas explicativas

Esta citação curta usa o formato em linha: #quote[uma passagem entre aspas duplas, com uma #quote[expressão citada] em seu interior].

Esta frase contém uma nota explicativa#footnote[Esta nota apresenta uma explicação em várias linhas.
  Ela deve ser composta em fonte menor, com entrelinha simples, sem espaço em relação à nota seguinte, e com as linhas de continuação alinhadas à primeira letra do texto.].
Outra nota#footnote[Esta é a segunda nota explicativa e deve continuar a numeração sem reiniciá-la na página.].

A citação longa deve ser apresentada sem aspas:

#quote(
  block: true,
  attribution: [(Autor, 2023, p.
    12).],
)[
  Uma citação direta com mais de três linhas deve ser destacada em bloco, com recuo padronizado em relação à margem esquerda.
  Recomenda-se o recuo de quatro centímetros.
  A fonte deve ser menor que a do texto utilizado no documento e o espaçamento entre linhas deve ser simples.
  Não devem ser utilizadas aspas delimitando a citação longa.
]

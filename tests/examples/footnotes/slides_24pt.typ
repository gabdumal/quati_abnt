// # 24 pt Slide Presentation. Apresentação em slides com corpo de 24 pt.
// This is a standalone presentation document without an ABNT profile or template.
//
#import "@preview/quati-abnt:0.3.0" as quati-abnt

// The reversed configuration order and explicit color verify that the transformations are independent.
#let quati_abnt_footnotes = quati-abnt.footnotes.configure()
#show: quati_abnt_footnotes.apply
#let quati_abnt_links = quati-abnt.links.configure(color: red)
#show: quati_abnt_links.apply

#set page(paper: "presentation-16-9", margin: 0.8in)
#set text(font: "Liberation Sans", size: 24pt, lang: "pt", region: "BR")

#align(center)[
  #text(size: 1.4em, weight: "bold")[Tipografia em uma apresentação]
]

Esta apresentação define o corpo do texto em 24 pt.
A nota de rodapé deve
ter aproximadamente 22 pt, usando o fator de 0,916667 em do módulo.
#footnote[VERIFICAÇÃO_TAMANHO_NOTA_24PT: Esta nota deve ser composta em 22 pt, proporcionalmente ao corpo de 24 pt da apresentação, e não com base fixa de 12 pt do padrão ABNT.
  Ela também contém um #link("https://typst.app/")[hiperlink] para exercitar o módulo de links.]

#pagebreak()

#align(center)[
  #text(size: 1.4em, weight: "bold")[Segundo slide]
]

O segundo slide mantém o mesmo estilo global de apresentação, com corpo de 24 pt.
#footnote[VERIFICAÇÃO_TAMANHO_NOTA_24PT_SEGUNDA: Esta segunda nota de rodapé também deve ser composta em 22 pt e manter a chamada vinculada.]

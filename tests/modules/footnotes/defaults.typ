// # Configuração padrão das notas de rodapé.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#show: quati-abnt.footnotes.configure()

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")
#set par(leading: 1.5em, spacing: 1em)

= Notas de rodapé em documento independente

Esta primeira página usa texto em corpo de 12 pt.
A nota de rodapé deve ter aproximadamente
11 pt (0,916667 em), mesmo sem o modelo de documento ABNT.
#footnote[VERIFICACAO_TAMANHO_NOTA_12PT: Esta nota de rodapé deve ter 11 pt, ou 0,916667 do tamanho do texto de 12 pt.]

#pagebreak()

#set text(size: 10pt)

Esta segunda página inicia um novo fluxo de texto em corpo de 10 pt.
A nota de rodapé deve ter aproximadamente 9,17 pt.
A quebra explícita de página torna intencional o novo estilo do fluxo; uma regra
local aninhada ao redor da chamada da nota não seria uma forma confiável de
formatar a entrada da nota de rodapé.
#footnote[VERIFICACAO_TAMANHO_NOTA_10PT: Esta nota de rodapé deve ter aproximadamente 9,17 pt, ou 0,916667 do tamanho do texto de 10 pt.]

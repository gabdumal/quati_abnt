// # Default Footnotes. Notas de Rodapé Padrão.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let quati_abnt_footnotes = quati-abnt.footnotes.configure()
#show: quati_abnt_footnotes.apply

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")

= Notas de rodapé em documento independente

Esta primeira página usa texto em corpo de 12 pt e apresenta duas notas na
mesma página.
A primeira nota é breve#footnote[Esta nota breve permite conferir a ausência de espaço vertical extra entre entradas.], enquanto a segunda é mais extensa#footnote[Esta nota explicativa ocupa várias linhas para permitir a inspeção do alinhamento das linhas de continuação.
  O marcador deve ficar associado à primeira linha, e as linhas seguintes devem começar alinhadas ao texto da nota, sem sobrepor a nota anterior.].

Uma terceira nota também permanece na mesma área de rodapé#footnote[Esta terceira nota ajuda a verificar que a linha separadora, a primeira entrada e as entradas seguintes mantêm distâncias consistentes.].

A sequência continua com chamadas curtas para testar a largura dos marcadores: quarta#footnote[Quarta nota.], quinta#footnote[Quinta nota.], sexta#footnote[Sexta nota.], sétima#footnote[Sétima nota.], oitava#footnote[Oitava nota.], nona#footnote[Nona nota.] e décima#footnote[
  Décima nota, com marcador de dois algarismos.
  #lorem(20)
].

#pagebreak()

#set text(size: 10pt)

Esta segunda página inicia um novo fluxo de texto em corpo de 10 pt.
A nota de
rodapé deve ter aproximadamente 9,17 pt, proporcionalmente ao corpo do texto.
#footnote[Esta nota deve ter aproximadamente 9,17 pt, ou 0,916667 do tamanho do texto de 10 pt.
  A quebra explícita de página torna intencional o novo estilo do fluxo; as regras das entradas de nota são uniformes dentro de cada sequência de páginas.]

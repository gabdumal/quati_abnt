// # Footnote and Hyperlink Compatibility. Compatibilidade entre notas de rodapé e hiperlinks.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

// The configuration order matches both document profiles.
#let quati_abnt_links = quati-abnt.links.configure(color: red)
#show: quati_abnt_links.apply
#let quati_abnt_footnotes = quati-abnt.footnotes.configure()
#show: quati_abnt_footnotes.apply

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")
#set heading(numbering: "1")

= Links e notas de rodapé <links-and-footnotes>

Hiperlink comum, colorido pelo módulo de links: #link("https://typst.app/")[Typst].

Uma citação: #cite(<typst:2026:documentation>).

Uma referência cruzada a esta seção: @links-and-footnotes.

A chamada da nota de rodapé deve usar a cor configurada pelo módulo de links.
#footnote[VERIFICAÇÃO_TAMANHO_NOTA_COM_LINK_12PT: Esta nota de rodapé, em um fluxo de 12 pt, deve ser composta em 11 pt.
  O link de retorno deve usar a cor configurada pelo módulo de links.
  A nota também pode conter um #link("https://typst.app/docs/")[hiperlink] comum sem interferir na numeração das notas.]

#bibliography("../../fixtures/references.bib")

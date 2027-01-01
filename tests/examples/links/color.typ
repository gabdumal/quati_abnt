// # Hyperlink Color Override. Sobrescrita da cor dos hiperlinks.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let quati_abnt_links = quati-abnt.links.configure(color: red)
#show: quati_abnt_links.apply
#set text(lang: "pt", region: "BR")
#set heading(numbering: "1")

= Links e referências <section:links>

Hiperlink: #link("https://typst.app/")[Typst].

Citação: #cite(<typst:2026:documentation>).

Referência cruzada: @section:links.

A chamada da nota de rodapé também usa a cor configurada para os hiperlinks.
#footnote[Conteúdo da nota de rodapé.]

#bibliography("../bibliography/references.bib")

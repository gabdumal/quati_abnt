// # Default Hyperlink Configuration. Configuração padrão dos hiperlinks.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let quati_abnt_links = quati-abnt.links.configure()
#show: quati_abnt_links.apply
#set text(lang: "pt", region: "BR")
#set heading(numbering: "1")

= Links e referências <links-section>

Hiperlink: #link("https://typst.app/")[Typst].

Citação: #cite(<typst:2026:documentation>).

Referência cruzada: @links-section.

A chamada da nota de rodapé também usa a cor configurada para os hiperlinks.
#footnote[Conteúdo da nota de rodapé.]

#bibliography("../bibliography/references.bib")

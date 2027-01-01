// # Bibliography and Hyperlink Compatibility. Compatibilidade entre a lista de referências e os hiperlinks.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

// The configuration order matches the article and academic-work profiles: the links module is configured first, followed by the bibliography transformer.
#let quati_abnt_links = quati-abnt.links.configure()
#show: quati_abnt_links.apply
#let quati_abnt_bibliography = quati-abnt.bibliography.configure()
#show: quati_abnt_bibliography.apply
#let cite_in_prose = quati_abnt_bibliography.components.cite_in_prose

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")

= Referências e hiperlinks

Hiperlink comum: #link("https://typst.app/docs/")[documentação do projeto].

Citação entre parênteses: #cite(<typst:2026:documentation>).

Citação em forma narrativa: #cite_in_prose(<typst:2026:documentation>, supplement: [p.
  12]).

O hiperlink e as duas formas de citação devem manter a cor configurada pelo módulo de links.

#pagebreak()

#bibliography("../../fixtures/references.bib")

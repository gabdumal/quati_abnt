// # Bibliography and Links Compatibility. Compatibilidade entre referências e ligações.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

// Match the configuration order used by the article and academic-work profiles:
// links first, followed by the bibliography document transformer.
#show: quati-abnt.links.configure()
#let (apply_bibliography, cite_prose) = quati-abnt.bibliography.configure()
#show: apply_bibliography

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 12pt)
#set par(leading: 1.5em, spacing: 1em)

= Bibliography and links

An ordinary hyperlink: #link("https://typst.app/docs/")[project documentation].

A parenthetical citation: @typst_manual.

A narrative citation: #cite_prose(<typst_manual>, supplement: [p. 12]).

The hyperlink and both citation forms should retain the links module's configured color.

#pagebreak()

#bibliography("../../fixtures/references.bib")

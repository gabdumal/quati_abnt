// # Links defaults. Padrões de ligações.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#show: quati-abnt.links.configure()
#set heading(numbering: "1")

= Links and references <links-section>

A hyperlink: #link("https://typst.app/")[Typst].

A citation: #cite(<typst_manual>).

A cross-reference: @links-section.

A footnote marker also uses the configured link color.
#footnote[Footnote content.]

#bibliography("../../fixtures/references.bib")

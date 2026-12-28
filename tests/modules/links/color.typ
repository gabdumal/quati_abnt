// # Links color override. Sobrescrita da cor das ligações.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#show: quati-abnt.links.configure(color_of_links: red)
#set heading(numbering: "1")

= Links and references <section:links>

A hyperlink: #link("https://typst.app/")[Typst].

A citation: #cite(<typst_manual>).

A cross-reference: @section:links.

A footnote marker also uses the configured link color.
#footnote[Footnote content.]

#bibliography("../../fixtures/references.bib")

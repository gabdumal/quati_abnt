// # Footnotes and Links Compatibility. Compatibilidade entre notas e ligações.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

// Keep the same configuration order used by both ABNT profiles.
#show: quati-abnt.links.configure()
#show: quati-abnt.footnotes.configure()

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 12pt)
#set par(leading: 1.5em, spacing: 1em)
#set heading(numbering: "1")

= Links and footnotes <links-and-footnotes>

An ordinary hyperlink: #link("https://typst.app/")[Typst].

A citation: #cite(<typst_manual>).

A cross-reference to this section: @links-and-footnotes.

The footnote marker should use the links module's configured color.
#footnote[FOOTNOTE_SIZE_CHECK_LINKS_12PT: This 12 pt flow footnote should render at 11 pt. Its backlink should use the links module's color, and it can contain an ordinary #link("https://typst.app/docs/")[hyperlink] without interfering with footnote numbering.]

#bibliography("../../fixtures/references.bib")

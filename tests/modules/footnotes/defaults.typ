// # Footnotes Defaults. Padrões das Notas de Rodapé.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#show: quati-abnt.footnotes.configure()

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 12pt)
#set par(leading: 1.5em, spacing: 1em)

= Footnotes in a standalone document

This first page uses a 12 pt text flow.
Its footnote should be approximately
11 pt (0.916667em), without the ABNT document template.
#footnote[FOOTNOTE_SIZE_CHECK_12PT: This footnote should be 11 pt, 0.916667 times the 12 pt flow size.]

#pagebreak()

#set text(size: 10pt)

This second page starts a new page run with 10 pt text.
Its footnote should be
approximately 9.17 pt.
The explicit page break makes the new flow-level style
intentional; a nested local set rule around a footnote call would not be a
reliable way to style the footnote entry.
#footnote[FOOTNOTE_SIZE_CHECK_10PT: This footnote should be approximately 9.17 pt, 0.916667 times the 10 pt flow size.]

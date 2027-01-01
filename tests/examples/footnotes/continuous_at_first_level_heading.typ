// # Continuous Explanatory Notes. Notas Explicativas Contínuas.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let quati_abnt_footnotes = quati-abnt.footnotes.configure()
#show: quati_abnt_footnotes.apply

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")
#set heading(numbering: "1.")

= Seção primária 1

A primeira nota explicativa recebe o número 1.
#footnote[Primeira nota explicativa do documento.]

== Seção secundária 1.1

Um título de segundo nível também não altera a sequência.
#footnote[Segunda nota explicativa do documento.]

= Seção primária 2

A numeração continua após outro título de primeiro nível.
#footnote[Terceira nota explicativa do documento.]

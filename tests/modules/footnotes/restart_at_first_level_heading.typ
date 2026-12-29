// # Restarting Explanatory Notes at First-Level Headings. Reinício de Notas Explicativas em Títulos de Primeiro Nível.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#show: quati-abnt.footnotes.configure(
  restart_numbering_at_first_level_heading: true,
)

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")
#set heading(numbering: "1.")

= Seção primária 1

A primeira nota explicativa desta seção primária deve receber o número 1.
#footnote[VERIFICAÇÃO_REINÍCIO_SEÇÃO_PRIMÁRIA_UM: Primeira nota da primeira seção primária.]

== Seção secundária 1.1

Um título de segundo nível não deve reiniciar a numeração das notas
explicativas.
Esta nota deve receber o número 2.
#footnote[VERIFICAÇÃO_REINÍCIO_SEÇÃO: Segunda nota da primeira seção primária.]

= Seção primária 2

Um título de primeiro nível reinicia a sequência.
Esta nota deve receber o número 1.
#footnote[VERIFICAÇÃO_REINÍCIO_SEÇÃO_PRIMÁRIA_DOIS: Primeira nota da segunda seção primária.]

== Seção secundária 2.1

Esta nota deve receber o número 2.
#footnote[VERIFICAÇÃO_REINÍCIO_SEGUNDA_SEÇÃO: Segunda nota da segunda seção primária.]

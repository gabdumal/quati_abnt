// # Continuous Explanatory Notes Across First-Level Headings. Notas Explicativas Contínuas entre Títulos de Primeiro Nível.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#show: quati-abnt.footnotes.configure(
  restart_numbering_at_first_level_heading: false,
)

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")
#set heading(numbering: "1.")

= Seção primária 1

Esta nota deve receber o número 1.
#footnote[VERIFICAÇÃO_CONTÍNUA_UM: Primeira nota do documento.]

= Seção primária 2

Um título de primeiro nível não reinicia a numeração quando a opção é falsa.
Esta nota deve receber o número 2.
#footnote[VERIFICAÇÃO_CONTÍNUA_DOIS: Segunda nota do documento.]

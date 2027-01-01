// # Default Editorial Note Configuration. Configuração padrão das notas editoriais.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 14pt, lang: "pt", region: "BR")
// This typography context illustrates note paragraphs inheriting indentation and spacing.
#set par(first-line-indent: 0.6cm, spacing: 0.8em)

#let quati_abnt_notes = quati-abnt.editorial_notes.configure()
#let editorial_note = quati_abnt_notes.components.editorial_note
#let todo_note = quati_abnt_notes.components.todo_note

= Configuração padrão

Este parágrafo estabelece o contexto tipográfico: Liberation Serif em 14 pt.

#editorial_note[
  Esta nota herda a família tipográfica e o tamanho de 14 pt do texto ao redor.

  Seus parágrafos também preservam o recuo da primeira linha e o espaçamento do contexto.
]

#todo_note[
  As notas de situação também herdam a mesma tipografia contextual.

  A formatação dos parágrafos é igualmente herdada do contexto.
]

O documento ao redor permanece em seu contexto tipográfico original.

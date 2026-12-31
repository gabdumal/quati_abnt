// # Editorial Note Visibility. Visibilidade das notas editoriais.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 14pt, lang: "pt", region: "BR")

#let visible_notes = quati-abnt.editorial_notes.configure(visible: true)
#let visible_todo_note = visible_notes.components.todo_note
#let hidden_notes = quati-abnt.editorial_notes.configure(visible: false)
#let hidden_todo_note = hidden_notes.components.todo_note

= Configuração de visibilidade

Este conteúdo comum deve permanecer visível em ambas as configurações.

#visible_todo_note[
  Esta nota visível deve aparecer no PDF.
]

#hidden_todo_note[
  NOTA OCULTA: este texto não deve aparecer no PDF final.
]

A configuração de ocultação suprime apenas as notas editoriais; ela não oculta
o conteúdo comum do documento nem a nota visível configurada separadamente.

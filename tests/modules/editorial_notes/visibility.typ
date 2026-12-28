// # Editorial Notes Visibility. Visibilidade das Notas Editoriais.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 14pt)
#set par(first-line-indent: 0.6cm, spacing: 0.8em)

#let (todo_note: visible_todo_note) = quati-abnt.editorial_notes.configure(display: true)
#let (todo_note: hidden_todo_note) = quati-abnt.editorial_notes.configure(display: false)

= Visibility configuration

This ordinary content must remain visible in both configurations.

#visible_todo_note[
  This visible note should appear in the PDF.
]

#hidden_todo_note[
  HIDDEN NOTE: this text must not appear in the final PDF.
]

The hidden configuration suppresses editorial notes only; it does not suppress
ordinary document content or the separately configured visible note above.

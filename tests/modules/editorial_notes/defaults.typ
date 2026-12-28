// # Editorial Notes Defaults. Padrões das Notas Editoriais.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 14pt)
#set par(first-line-indent: 0.6cm, spacing: 0.8em)

#let (editorial_note, todo_note) = quati-abnt.editorial_notes.configure()

= Default configuration

This paragraph establishes the surrounding context: Liberation Serif at 14 pt.

#editorial_note[
  This note inherits the surrounding font family and 14 pt font size.

  Its paragraphs also retain the surrounding first-line indentation and spacing.
]

#todo_note[
  The status-note constructors inherit the same contextual typography.

  Their paragraph formatting is inherited as well.
]

The surrounding document remains in its original text context.

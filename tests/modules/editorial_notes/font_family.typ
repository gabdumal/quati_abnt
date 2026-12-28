// # Editorial Notes Font Family. Família tipográfica das Notas Editoriais.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 14pt)
#set par(first-line-indent: 0.6cm, spacing: 0.8em)

#let (editorial_note: sans_editorial_note) = quati-abnt.editorial_notes.configure(
  font_family: "Liberation Sans",
)
#let (editorial_note: mono_editorial_note) = quati-abnt.editorial_notes.configure(
  font_family: "Liberation Mono",
)

= Independent font-family configuration

This ordinary paragraph uses Liberation Serif at 14 pt.

#sans_editorial_note[
  This note uses Liberation Sans, while inheriting the surrounding 14 pt size.

  It also inherits paragraph indentation and spacing from its context.
]

#mono_editorial_note[
  This independently configured note uses Liberation Mono at the same contextual size.

  Its paragraph properties remain contextual too.
]

#[
  #set text(size: 9pt)
  #sans_editorial_note[
    This note is placed in a smaller surrounding text scope.
    Its font family is
    overridden, but its 9 pt size and the surrounding paragraph settings are inherited.
  ]
]

This paragraph remains Liberation Serif at 14 pt.
The note-specific font-family
options do not alter the surrounding content or each other.

// # Editorial Note Font Family. Família tipográfica das notas editoriais.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 14pt, lang: "pt", region: "BR")
// This explicit typographic context illustrates that changing the note font family does not alter paragraph indentation or spacing.
#set par(first-line-indent: 0.6cm, spacing: 0.8em)

#let sans_notes = quati-abnt.editorial_notes.configure(
  font_family: "Liberation Sans",
)
#let sans_editorial_note = sans_notes.components.editorial_note
#let mono_notes = quati-abnt.editorial_notes.configure(
  font_family: "Liberation Mono",
)
#let mono_editorial_note = mono_notes.components.editorial_note

= Configuração independente da família tipográfica

Este parágrafo comum usa Liberation Serif em 14 pt.

#sans_editorial_note[
  Esta nota usa Liberation Sans e herda o tamanho de 14 pt do contexto.

  Ela também herda o recuo da primeira linha e o espaçamento dos parágrafos.
]

#mono_editorial_note[
  Esta nota, configurada de forma independente, usa Liberation Mono e mantém o mesmo tamanho contextual.

  Suas propriedades de parágrafo também são herdadas do contexto.
]

#[
  #set text(size: 9pt)
  #sans_editorial_note[
    Esta nota está em um escopo de texto com tamanho menor.
    Sua família tipográfica é substituída, mas o tamanho de 9 pt e as configurações de parágrafo são herdados do contexto.
  ]
]

Este parágrafo permanece em Liberation Serif e 14 pt.
As opções de família tipográfica das notas não alteram o conteúdo ao redor nem umas às outras.

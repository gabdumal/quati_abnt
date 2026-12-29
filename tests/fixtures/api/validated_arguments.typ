// Exercises explicitly named arguments, the valid `none` placement choice,
// including the default and an explicit override for standalone foreign text.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#quati-abnt.common.components.format_text_for_foreign_language(language_tag: "en-GB")[A passage in English.]

#let (editorial_note,) = quati-abnt.editorial_notes.configure()

#quati-abnt.common.components.equation(placement: none, width: 50%)[
  $1 + 1 = 2$
]

#editorial_note(
  fill: none,
  stroke: none,
  prefixes: ((body: [Sem contorno]),),
)[A nota pode omitir o preenchimento e o contorno explicitamente.]

#editorial_note(
  stroke: (paint: blue, thickness: 0.5pt, cap: "round", join: "bevel", dash: "dashed", miter-limit: 4.0),
)[A nota também aceita uma configuração válida de traço.]

#quati-abnt.common.components.equation(placement: none, width: 50% - 1pt)[
  $2 + 2 = 4$
]

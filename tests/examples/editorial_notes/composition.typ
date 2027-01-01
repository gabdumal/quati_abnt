// # Editorial Note Composition. Composição das notas editoriais.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 14pt, lang: "pt", region: "BR")

#let quati_abnt_notes = quati-abnt.editorial_notes.configure()
#let (
  editorial_note,
  create_status_note,
  todo_note,
  progress_note,
  done_note,
  open_discussion_note,
  closed_discussion_note,
) = quati_abnt_notes.components

#let review_note = (
  prefixes: none,
  it,
) => {
  let color = oklch(82.01%, 0.159, 323.15deg)
  create_status_note(
    fill: color,
    prefixes: prefixes,
    label: "REVISAR",
    stroke: color.saturate(50%),
    it,
  )
}

#let note_from_author = (
  author: "Editor",
  note: editorial_note,
  it,
) => note(
  prefixes: ((body: author),),
  it,
)

= Composição das notas

#editorial_note[
  Uma nota editorial simples.
]

#editorial_note(
  prefixes: (
    (body: [Gabriel], fill: yellow),
    (body: [REVISÃO], fill: color.luma(90%)),
  ),
)[Uma nota com vários prefixos.]

#editorial_note(
  stroke: (paint: navy, thickness: 2pt, cap: "round"),
  prefixes: ((body: [PARECER], stroke: (paint: teal)),),
)[O prefixo herda a espessura e o acabamento da borda externa, substituindo apenas a cor.]

#todo_note(prefixes: ((body: [DOCUMENTAÇÃO]),))[Uma tarefa pendente.]
#progress_note[Uma tarefa em andamento.]
#done_note[Uma tarefa concluída.]
#open_discussion_note[Uma discussão ainda aberta.]
#closed_discussion_note[Uma discussão encerrada.]
#review_note[Conteúdo que precisa ser revisado.]
#note_from_author(
  author: "Alice",
)[Uma nota atribuída a uma autora, construída a partir da função editorial_note do módulo.]

#editorial_note[
  Uma nota externa pode conter outra nota.
  #todo_note[Conteúdo da nota aninhada.]
]

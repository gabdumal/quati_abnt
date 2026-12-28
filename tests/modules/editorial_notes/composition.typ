// # Editorial Notes Composition. Composição das Notas Editoriais.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(paper: "a4", margin: 1cm)
#set text(font: "Liberation Serif", size: 14pt)
#set par(first-line-indent: 0.6cm, spacing: 0.8em)

#let (
  editorial_note,
  create_status_note,
  todo_note,
  progress_note,
  done_note,
  open_discussion_note,
  closed_discussion_note,
) = quati-abnt.editorial_notes.configure()

#let review_note = (
  prefixes: none,
  it,
) => {
  let color = oklch(82.01%, 0.159, 323.15deg)
  create_status_note(
    fill: color,
    prefixes: prefixes,
    status: "REVISAR",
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

= Note composition

#editorial_note[
  A simple editorial note.
]

#editorial_note(
  prefixes: (
    (body: [GABRIEL], fill: yellow),
    (body: [REVISÃO], fill: color.luma(90%)),
  ),
)[A note with multiple prefixes.]

#todo_note(prefixes: ((body: [DOCUMENTAÇÃO]),))[An item awaiting work.]
#progress_note[A task currently in progress.]
#done_note[A completed task.]
#open_discussion_note[A discussion that remains open.]
#closed_discussion_note[A discussion that has been closed.]
#review_note[Content that needs review.]
#note_from_author(author: "Alice")[An author-specific note built from the module's editorial_note function.]

#editorial_note[
  An outer note can contain another note.
  #todo_note[Nested note content.]
]

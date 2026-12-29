// # Components. Componentes.

#import "data/terms.typ": term_for_key
#import "packages.typ": (
  quati-abnt, quati-abnt.academic_work.components.include_epigraph_for_academic_work,
  quati-abnt.academic_work.components.print_people_for_academic_work,
  quati-abnt.academic_work.components.print_person_for_academic_work, quati-abnt.common.components.equation,
  quati-abnt.common.components.format_figure_for_document, quati-abnt.common.components.format_table_for_document,
  quati-abnt.common.components.format_text_for_foreign_language,
  quati-abnt.common.components.source_for_author_created_content,
)


// ## Bibliography. Referências.
#let (
  apply_bibliography_to_document,
  cite_in_prose,
) = quati-abnt.bibliography.configure()


// ## Editorial notes. Notas editoriais.
#let (
  closed_discussion_note,
  create_note_for_status,
  done_note,
  editorial_note,
  open_discussion_note,
  progress_note,
  todo_note,
) = quati-abnt.editorial_notes.configure(
  font_family: quati-abnt.common.style.font_family_of_sans_serif_text,
  visible: true,
)

#let review_note = (
  prefixes: none,
  it,
) => {
  let color = oklch(82.01%, 0.159, 323.15deg)
  create_note_for_status(
    fill: color,
    prefixes: prefixes,
    label: "REVISAR",
    stroke: color.saturate(50%),
    it,
  )
}

#let note_from_alice = (
  note: editorial_note,
  it,
) => {
  let color = oklch(85%, 0.097, 19.33deg)
  note(
    prefixes: (
      (
        fill: color,
        body: "Alice",
        stroke: color.saturate(25%),
      ),
    ),
    it,
  )
}

#let note_from_gabriel = (
  note: editorial_note,
  it,
) => {
  let color = oklch(80.43%, 0.1, 278.25deg)
  note(
    prefixes: (
      (
        body: "Gabriel",
        fill: color,
        stroke: color.saturate(25%),
      ),
    ),
    it,
  )
}

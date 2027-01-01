// # Components. Componentes.

#import "packages.typ": quati-abnt
#import "profile.typ": quati_abnt_bibliography, quati_abnt_editorial_notes, template
#import "data/terms.typ": term


// ## Imported. Importados.

#let include_annex = quati-abnt.supplementary_material.include_annex
#let include_appendix = quati-abnt.supplementary_material.include_appendix

#let (
  closed_discussion_note,
  create_status_note,
  done_note,
  editorial_note,
  open_discussion_note,
  progress_note,
  todo_note,
) = quati_abnt_editorial_notes.components

#let (cite_in_prose,) = quati_abnt_bibliography.components

#let (
  breakable,
  capitalize_first_letter,
  ending_for_gender,
  equation,
  illustration,
  format_table,
  foreign_language,
  include_abstract,
  include_abstracts,
  include_acknowledgements,
  include_glossary,
  include_opening,
  print_people,
  print_person,
  source_for_author_created_content,
  term_from_list,
) = template.components


// ## Custom. Customizados.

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

#let note_from_alice = (
  note: editorial_note,
  it,
) => {
  let color = oklch(85%, 0.097, 19.33deg)
  note(
    prefixes: (
      (
        body: "Alice",
        fill: color,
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
        fill: color,
        body: "Gabriel",
        stroke: color.saturate(25%),
      ),
    ),
    it,
  )
}

// # Information footer. Rodapé de informação.

#import "source.typ": source_for_author_created_content
#import "validation.typ": require_array, require_content

#let format_footer_of_figure(
  note: none,
  source: none,
) = {
  if source != none and source != false {
    require_content(source, "source")
  }

  if note != none {
    if type(note) == array {
      require_array(note, "note", allow_empty: false)
      for note_index in range(note.len()) { require_content(note.at(note_index), "note[" + str(note_index) + "]") }
    } else {
      require_content(note, "note")
    }
  }

  [
    // NBR 14724:2024 5.8: identify the source; use author-created wording when no external source is supplied.
    // `source: false` is a project opt-out retained for compatibility and intentionally omits this required element.
    #if not source == false [
      Fonte:
      #if source == none {
        [#source_for_author_created_content().]
      } else {
        source
      }
      #parbreak()
    ]
    #if note != none {
      if type(note) == array {
        for (note_index, note_content) in note.enumerate() {
          [Nota #(note_index + 1): #note_content]
          parbreak()
        }
      } else {
        [Nota: #note]
      }
    }
  ]
}

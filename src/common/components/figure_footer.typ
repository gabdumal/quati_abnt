// # Information footer. Rodapé de informação.

#import "source.typ": source_for_content_created_by_authors
#import "validation.typ": require_array, require_content

#let figure_footer(
  note: none,
  source: none,
) = {
  if source != none and source != false { require_content(source, "source") }

  if note != none {
    if type(note) == array {
      require_array(note, "note", allow_empty: false)
      for index in range(note.len()) { require_content(note.at(index), "note[" + str(index) + "]") }
    } else {
      require_content(note, "note")
    }
  }

  [
    // Figures must have a source, except if explicitly defined.
    #if not source == false [
      Fonte:
      #if source == none {
        [#source_for_content_created_by_authors().]
      } else {
        source
      }
      #parbreak()
    ]
    #if note != none {
      if type(note) == array {
        for (index, item) in note.enumerate() {
          [Nota #(index + 1): #item]
          parbreak()
        }
      } else {
        [Nota: #note]
      }
    }
  ]
}

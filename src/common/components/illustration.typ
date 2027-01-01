// # Illustration. Ilustração.
// NBR 14724:2024 §5.8.

#import "../style.typ": (
  font_size_of_common_text, font_size_of_smaller_text, line_leading_of_simple_text, paragraph_spacing_of_simple_text,
)
#import "source.typ": source_for_author_created_content
#import "validation.typ": fail_validation, require_array, require_content, require_relative_width


// ## Illustration Footer. Rodapé da ilustração.

#let footer_of_illustration(
  note: none,
  source: auto,
) = {
  let resolved_source = if source == auto {
    source_for_author_created_content() + sym.dot.basic
  } else {
    source
  }

  if resolved_source != none {
    require_content(resolved_source, "source")
  }

  if note != none {
    if type(note) == array {
      require_array(note, "note", allow_empty: false)
      for note_index in range(note.len()) {
        require_content(
          note.at(note_index),
          "note[" + str(note_index) + "]",
        )
      }
    } else {
      require_content(note, "note")
    }
  }

  [
    // NBR 14724:2024 §5.8 requires a source even for author-created illustrations. `source: none` is an explicit project opt-out.
    #if resolved_source != none {
      [Fonte: ]
      resolved_source
    }
    #if note != none {
      if resolved_source != none { parbreak() }
      if type(note) == array {
        for (note_index, note_content) in note.enumerate() {
          if note_index > 0 { parbreak() }
          [Nota #(note_index + 1): #note_content]
        }
      } else {
        [Nota: #note]
      }
    }
  ]
}


#let illustration(
  body,
  note: none,
  source: auto,
  width: none,
) = {
  require_content(body, "body")
  if width == none {
    fail_validation("width", "this argument is required; provide a length or relative width such as `50%`.")
  }
  if width == auto {
    fail_validation("width", "provide an explicit length or relative width; `auto` is not supported.")
  }
  require_relative_width(width, "width")

  set figure(gap: paragraph_spacing_of_simple_text)
  set figure.caption(position: top, separator: [ #sym.dash.em ])

  let content = [
    // subpar marks child figures as unoutlined, so this rule affects only principal figures.
    // Keep the original FigureElem: reconstructing it with it.func() creates a second counted/outlinable figure and makes counters and outlines contain duplicate entries.
    #show figure.where(outlined: true): it => {
      let footer = if source == none and note == none {
        []
      } else {
        block(
          width: 100%,
          above: paragraph_spacing_of_simple_text,
        )[
          #set text(size: font_size_of_smaller_text)
          #set par(
            first-line-indent: 0pt,
            leading: line_leading_of_simple_text,
            spacing: paragraph_spacing_of_simple_text,
          )
          #align(
            start,
            footer_of_illustration(
              note: note,
              source: source,
            ),
          )
        ]
      }

      // Establish one width context for the figure and footer. Leave this outer block breakable by default; `breakable()` opts the native figure into page breaks.
      // Do not set the figure's width directly, since that style can leak into nested blocks.
      align(
        center,
        block(
          width: width,
          above: auto,
          below: auto,
        )[
          #it
          #footer
        ],
      )
    }

    #set image(width: 100%)

    #show figure.caption: set text(size: font_size_of_common_text)
    #show figure.caption: set par(
      leading: line_leading_of_simple_text,
      spacing: paragraph_spacing_of_simple_text,
    )

    // Gutter around sub-figures.
    #set grid(
      align: bottom,
      gutter: paragraph_spacing_of_simple_text,
    )

    #body
  ]

  content
}

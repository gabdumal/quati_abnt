// # Figures. Figuras.
// NBR 14724:2024 5.8, NBR 14724:2024 5.9

#import "../style.typ": (
  font_size_of_common_text, font_size_of_smaller_text, line_leading_of_smaller_text,
  block_margin_around_figure, block_margin_of_common_text,
)
#import "figure_footer.typ": format_footer_of_figure
#import "validation.typ": (
  fail_validation, require_array, require_boolean, require_content, require_one_of, require_relative_width,
)

#let format_caption_of_figure(it) = context {
  // NBR 14724:2024 5.8
  // The caption follows the active profile line spacing.
  let line_leading_of_active_flow = par.leading
  set text(
    size: font_size_of_common_text,
  )
  set par(
    leading: line_leading_of_active_flow,
    spacing: line_leading_of_active_flow,
  )
  it
}

#let format_information_of_figure(
  note: none,
  source: none,
) = context {
  // NBR 14724:2024 5.8
  // Source and notes should be in a smaller font size
  set par(
    first-line-indent: 0cm,
    leading: line_leading_of_smaller_text,
    spacing: line_leading_of_smaller_text,
  )
  set text(
    size: font_size_of_smaller_text,
  )
  // Source and notes should be aligned to the left
  set align(start)

  format_footer_of_figure(
    note: note,
    source: source,
  )
}

#let include_information_of_figure(
  note: none,
  source: none,
  width: auto,
) = {
  require_relative_width(width, "width")

  set align(center)
  block(
    above: block_margin_of_common_text,
    below: block_margin_of_common_text,
    width: width,
  )[
    #format_information_of_figure(
      source: source,
      note: note,
    )
  ]
}

#let format_figure_layout(
  include_information: false,
  note: none,
  source: none,
  sticky: false,
  it,
) = {
  require_boolean(include_information, "include_information")
  require_boolean(sticky, "sticky")
  if note != none and type(note) == array {
    require_array(note, "note", allow_empty: false)
    for note_index in range(note.len()) { require_content(note.at(note_index), "note[" + str(note_index) + "]") }
  }
  if source != none and source != false { require_content(source, "source") }
  require_content(it.body, "figure.body")

  layout(
    container_size => {
      let width_of_figure_body = measure(
        width: container_size.width,
        it.body,
      ).width

      block(
        breakable: true,
        sticky: sticky,
        width: 100%,
      )[
        // The caption of a figure should be on top of the figure.
        #block(
          sticky: true,
          width: width_of_figure_body,
          below: block_margin_of_common_text,
          format_caption_of_figure(
            it.caption,
          ),
        )

        #show figure: it => {
          align(
            bottom,
            format_figure_layout(it),
          )
        }

        #it.body

        #if include_information {
          include_information_of_figure(
            source: source,
            note: note,
            width: width_of_figure_body,
          )
        }
      ]
    },
  )
}

#let wrap_figure_with_vertical_spacing = content_of_figure_for_output => block(
  above: block_margin_around_figure,
  below: block_margin_around_figure,
  breakable: true,
)[
  #content_of_figure_for_output
]

#let format_figure_for_document(
  note: none,
  placement: none,
  source: none,
  sticky: false,
  it,
) = {
  require_one_of(placement, "placement", (none, auto, top, bottom))
  require_boolean(sticky, "sticky")
  if note != none {
    if type(note) == array {
      require_array(note, "note", allow_empty: false)
      for note_index in range(note.len()) { require_content(note.at(note_index), "note[" + str(note_index) + "]") }
    } else {
      require_content(note, "note")
    }
  }
  if source != none and source != false { require_content(source, "source") }
  require_content(it, "it")

  set block(breakable: true)
  set grid(gutter: block_margin_of_common_text)

  show figure: it => {
    let content_of_figure_for_output = format_figure_layout(
      include_information: true,
      note: note,
      source: source,
      sticky: sticky,
      it,
    )

    set block(breakable: true)
    if placement == none {
      wrap_figure_with_vertical_spacing(content_of_figure_for_output)
    } else {
      let alignment_of_floating_figure = if placement == auto {
        auto
      } else if (placement == top or placement == bottom) {
        placement + center
      } else {
        fail_validation("placement", "expected one of none, auto, top, or bottom.")
      }

      place(
        clearance: block_margin_around_figure,
        float: true,
        alignment_of_floating_figure,
        content_of_figure_for_output,
      )
    }
  }

  it
}

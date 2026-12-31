// # Figures. Figuras.
// NBR 14724:2024 §5.8.

#import "../style.typ": (
  font_size_of_common_text, font_size_of_smaller_text, line_leading_of_simple_text, margin_of_block_of_common_text,
  paragraph_spacing_of_simple_text,
)
#import "figure_footer.typ": format_footer_of_figure
#import "validation.typ": (
  fail_validation, require_array, require_boolean, require_content, require_one_of, require_relative_width,
)

#let format_caption_of_figure(body) = context {
  require_content(body, "body")
  // NBR 14724:2024 §5.1–5.2 and §5.8: illustration titles use simple spacing, but common font size. The 12 pt body size is recommended by 5.1; the active base size remains configurable.
  set text(
    size: font_size_of_common_text,
  )
  set par(
    leading: line_leading_of_simple_text,
    spacing: paragraph_spacing_of_simple_text,
  )
  body
}

#let format_information_of_figure(
  note: none,
  source: none,
) = context {
  // NBR 14724:2024 §5.1–5.2 and §5.8: sources and legends use smaller, uniform text and simple spacing.
  set text(size: font_size_of_smaller_text)
  set par(
    first-line-indent: 0cm,
    leading: line_leading_of_simple_text,
    spacing: paragraph_spacing_of_simple_text,
  )
  // Source and notes should be aligned to the left.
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
  // Figure blocks inherit the active flow; their captions and source notes set their own required compact text spacing.
  block(
    above: auto,
    below: auto,
    width: width,
  )[
    #format_information_of_figure(
      source: source,
      note: note,
    )
  ]
}

#let format_figure_layout(
  it,
  include_information: false,
  note: none,
  source: none,
  sticky: false,
) = {
  require_content(it.body, "figure.body")
  require_boolean(include_information, "include_information")
  require_boolean(sticky, "sticky")
  if note != none {
    if type(note) == array {
      require_array(note, "note", allow_empty: false)
      for note_index in range(note.len()) {
        require_content(note.at(note_index), "note[" + str(note_index) + "]")
      }
    } else {
      require_content(note, "note")
    }
  }
  if source != none and source != false { require_content(source, "source") }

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
        above: auto,
        below: auto,
      )[
        // The caption of a figure should be on top of the figure.
        #block(
          sticky: true,
          width: width_of_figure_body,
          above: auto,
          below: auto,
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

#let wrap_figure_with_vertical_spacing = body => block(
  above: auto,
  below: auto,
  breakable: true,
)[
  #body
]

#let format_figure(
  body,
  note: none,
  placement: none,
  source: none,
  sticky: false,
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
  // `false` remains a deliberate package opt-out; omitting a source is not ABNT-conforming.
  if source != none and source != false {
    require_content(source, "source")
  }
  require_content(body, "body")

  set block(
    breakable: true,
    above: auto,
    below: auto,
  )
  set grid(
    gutter: margin_of_block_of_common_text,
  )

  show figure: it => {
    let content_of_figure_for_output = format_figure_layout(
      include_information: true,
      note: note,
      source: source,
      sticky: sticky,
      it,
    )

    set block(
      breakable: true,
      above: auto,
      below: auto,
    )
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
        clearance: margin_of_block_of_common_text,
        float: true,
        alignment_of_floating_figure,
        content_of_figure_for_output,
      )
    }
  }

  body
}

// # Headings. Títulos.

#import "../../common/components/font_family.typ": font_family_of_highlighted_text_state
#import "../style.typ": (
  line_leading_of_academic_work_text, factor_of_one_and_a_half_line_spacing, font_scale_of_larger_text,
)

#let style_heading_for_document(
  highlight_heading_with_larger_text: false,
  font_size_of_active_text: none,
  line_leading_of_active_flow: line_leading_of_academic_work_text,
  it,
) = {
  // Resolve heading dimensions from the active text flow so custom base sizes remain proportional.
  let font_size_of_heading = font_size_of_active_text
  let font_weight_of_heading = "regular"
  let text_style_of_heading = "normal"
  let should_capitalize_heading = false
  let should_underline_heading = false

  if it.level == 1 {
    font_weight_of_heading = "bold"
    if highlight_heading_with_larger_text {
      font_size_of_heading = font_size_of_active_text * font_scale_of_larger_text
    } else {
      should_capitalize_heading = true
    }
  } else if it.level == 2 {
    if highlight_heading_with_larger_text {
      font_size_of_heading = font_size_of_active_text * font_scale_of_larger_text
    } else {
      should_capitalize_heading = true
    }
  } else if it.level == 3 {
    font_weight_of_heading = "bold"
  } else if it.level == 4 {} else if it.level >= 5 {
    text_style_of_heading = "italic"
  }

  let line_leading_of_heading = (font_size_of_heading / font_size_of_active_text) * line_leading_of_active_flow
  let block_margin_per_side_of_heading = font_size_of_heading * factor_of_one_and_a_half_line_spacing

  return (
    font_size_of_heading,
    line_leading_of_heading,
    block_margin_per_side_of_heading,
    should_capitalize_heading,
    font_weight_of_heading,
    text_style_of_heading,
    should_underline_heading,
  )
}

#let format_content_of_heading = (
  should_capitalize_heading: false,
  should_underline_heading: false,
  it,
) => {
  if should_capitalize_heading {
    it = upper(it)
  }
  if should_underline_heading {
    it = underline(it)
  }
  it
}

#let format_heading_for_document(
  highlight_heading_with_larger_text: false,
  it,
) = context {
  // NBR 14724:2024 5.2.2.

  set text(
    font: font_family_of_highlighted_text_state.get(),
  )

  let (
    font_size_of_heading,
    line_leading_of_heading,
    block_margin_per_side_of_heading,
    should_capitalize_heading,
    font_weight_of_heading,
    text_style_of_heading,
    should_underline_heading,
  ) = style_heading_for_document(
    highlight_heading_with_larger_text: highlight_heading_with_larger_text,
    font_size_of_active_text: text.size,
    line_leading_of_active_flow: par.leading,
    it,
  )

  let supplement_prefix_of_heading = none
  let supplement_separator_of_heading = none
  let column_gap_of_heading_numbering = measure(sym.dash).width

  set par(
    leading: line_leading_of_heading,
    spacing: line_leading_of_heading,
    first-line-indent: 0pt,
  )
  set text(
    size: font_size_of_heading,
    weight: font_weight_of_heading,
    style: text_style_of_heading,
  )

  if it.supplement == [Apêndice] {
    // NBR 14724:2024 4.2.3.3.
    // Appendixes must have the supplement "APÊNDICE" before its numbering and an em-dash after it.
    supplement_prefix_of_heading = "Apêndice"
    supplement_separator_of_heading = sym.dash.em
    column_gap_of_heading_numbering = measure(sym.space).width
  } else if it.supplement == [Anexo] {
    // NBR 14724:2024 4.2.3.4.
    // Annexes must have the supplement "ANEXO" before its numbering and an em-dash after it.
    supplement_prefix_of_heading = "Anexo"
    supplement_separator_of_heading = sym.dash.em
    column_gap_of_heading_numbering = measure(sym.space).width
  }

  let format_numbering_prefix_of_heading = numbering => format_content_of_heading(
    should_capitalize_heading: should_capitalize_heading,
    should_underline_heading: should_underline_heading,
  )[
    #supplement_prefix_of_heading
    #counter(heading).display(numbering)
    #supplement_separator_of_heading
  ]

  let content_of_heading = format_content_of_heading(
    should_capitalize_heading: should_capitalize_heading,
    should_underline_heading: should_underline_heading,
    it.body,
  )

  // NBR 14724:2024 5.2.2. Use one physical 1.5-line margin on each side.
  let block_margin_of_heading = block_margin_per_side_of_heading * 2
  block(
    above: block_margin_of_heading,
    below: block_margin_of_heading,
    width: 100%,
  )[
    #if it.numbering == none {
      // Headings without numbering should be aligned to the center.
      align(center)[#content_of_heading]
    } else {
      // For headings with multiple lines, align subsequent lines with the first one.
      grid(
        columns: 2,
        rows: 1,
        // Numbering indicator should be separated from the title by a single space.
        column-gutter: column_gap_of_heading_numbering,
        format_numbering_prefix_of_heading(it.numbering), content_of_heading,
      )
    }
  ]
}

// # Headings. Títulos.

#import "../../common/components/font_family.typ": font_family_of_highlighted_text_state
#import "../style.typ": factor_of_one_and_a_half_line_spacing, font_scale_of_larger_text
#import "validation.typ": require_text_size, require_type

// Register a PDF bookmark without adding a visible heading or reserving layout space.
#let register_pdf_bookmark_for_document(it) = {
  show heading.where(outlined: false, bookmarked: true): none
  heading(
    level: 1,
    numbering: none,
    outlined: false,
    bookmarked: true,
  )[#it]
}

#let style_heading_for_document(
  highlight_heading_with_larger_text: false,
  font_size_of_active_text: none,
  line_leading_of_active_flow: none,
  it,
) = {
  require_text_size(font_size_of_active_text, "font_size_of_active_text")
  require_type(
    line_leading_of_active_flow,
    "line_leading_of_active_flow",
    length,
    expectation: "a length",
  )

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
  // NBR 14724:2024 5.2.2: heading spacing and continuation-line alignment.
  // NBR 6024:2012 4.1(j) requires hierarchical typographic distinction; the exact level-to-style mapping below is the project convention.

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
  // NBR 6024:2012 4.1(c) and NBR 14724:2024 5.2.2: one character space after the section indicator.
  let column_gap_of_heading_numbering = measure(sym.space).width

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
    // NBR 14724:2024 4.2.3.3: APÊNDICE + consecutive uppercase letter + dash + title.
    supplement_prefix_of_heading = "APÊNDICE"
    supplement_separator_of_heading = sym.dash.em
    column_gap_of_heading_numbering = measure(sym.space).width
  } else if it.supplement == [Anexo] {
    // NBR 14724:2024 4.2.3.4: ANEXO + consecutive uppercase letter + dash + title.
    supplement_prefix_of_heading = "ANEXO"
    supplement_separator_of_heading = sym.dash.em
    column_gap_of_heading_numbering = measure(sym.space).width
  }

  let format_numbering_prefix_of_heading = numbering => {
    let prefix = if supplement_prefix_of_heading == none {
      [#counter(heading).display(numbering)]
    } else {
      [#supplement_prefix_of_heading#sym.space#counter(heading).display(
          numbering,
        )#sym.space#supplement_separator_of_heading]
    }
    format_content_of_heading(
      should_capitalize_heading: should_capitalize_heading,
      should_underline_heading: should_underline_heading,
      prefix,
    )
  }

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
      // NBR 14724:2024 5.2.3: unnumbered section titles are centered.
      align(center)[#content_of_heading]
    } else {
      // NBR 14724:2024 5.2.2: continuation lines align below the first title character.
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

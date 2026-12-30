// # Headings. Títulos.

#import "../../common/components/font_family.typ": font_family_of_highlighted_text_state
#import "../style.typ": font_scale_of_larger_text
#import "validation.typ": require_text_size, require_type

// Register a PDF bookmark without adding a visible heading or reserving layout space.
#let register_pdf_bookmark(it) = {
  show heading.where(outlined: false, bookmarked: true): none
  heading(
    level: 1,
    numbering: none,
    outlined: false,
    bookmarked: true,
  )[#it]
}

#let style_heading(
  highlight_heading_with_larger_text: false,
  font_size_of_active_text: none,
  line_leading_of_active_flow: none,
  paragraph_spacing_of_active_flow: none,
  it,
) = {
  require_text_size(font_size_of_active_text, "font_size_of_active_text")
  require_type(
    line_leading_of_active_flow,
    "line_leading_of_active_flow",
    length,
    expectation: "a length",
  )
  require_type(
    paragraph_spacing_of_active_flow,
    "paragraph_spacing_of_active_flow",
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

  let scale_of_heading_text_size = font_size_of_heading / font_size_of_active_text
  let line_leading_of_heading = scale_of_heading_text_size * line_leading_of_active_flow
  let paragraph_spacing_of_heading = scale_of_heading_text_size * paragraph_spacing_of_active_flow
  return (
    font_size_of_heading,
    line_leading_of_heading,
    paragraph_spacing_of_heading,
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

#let format_heading(
  highlight_heading_with_larger_text: false,
  it,
) = context {
  // NBR 14724:2024 §5.2.2: heading spacing and continuation-line alignment. NBR 6024:2012 §4.1(j) requires hierarchical typographic distinction; the exact level-to-style mapping below is the project convention.

  set text(
    font: font_family_of_highlighted_text_state.get(),
  )

  let (
    font_size_of_heading,
    line_leading_of_heading,
    paragraph_spacing_of_heading,
    should_capitalize_heading,
    font_weight_of_heading,
    text_style_of_heading,
    should_underline_heading,
  ) = style_heading(
    highlight_heading_with_larger_text: highlight_heading_with_larger_text,
    font_size_of_active_text: text.size,
    line_leading_of_active_flow: par.leading,
    paragraph_spacing_of_active_flow: par.spacing,
    it,
  )

  // NBR 6024:2012 §4.1(c) and NBR 14724:2024 §5.2.2: one character space after the section indicator.
  let column_gap_of_heading_numbering = measure(sym.space).width

  let format_numbering_prefix_of_heading = numbering => {
    let prefix = counter(heading).display(numbering)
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

  // NBR 14724:2024 §5.2.2 and NBR 6022:2018 §6.1: preserve the profile's heading rhythm. `auto` inherits the active paragraph spacing on both sides; a weak page break suppresses the redundant pre-title gap on a fresh section page.
  block(
    above: auto,
    below: auto,
    width: 100%,
  )[
    #set par(
      leading: line_leading_of_heading,
      spacing: paragraph_spacing_of_heading,
      first-line-indent: 0pt,
    )
    #set text(
      size: font_size_of_heading,
      weight: font_weight_of_heading,
      style: text_style_of_heading,
    )

    #if it.numbering == none {
      // NBR 14724:2024 §5.2.3: unnumbered section titles are centered.
      align(
        center,
        content_of_heading,
      )
    } else {
      // NBR 14724:2024 §5.2.2: continuation lines align below the first title character.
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

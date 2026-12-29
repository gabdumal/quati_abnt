// # Headings. Títulos.

#import "../../common/components/font_family.typ": font_family_for_highlighted_text_state
#import "../style.typ": leading_for_common_text, scale_for_larger_text, spacing_of_one_and_a_half

#let get_styling_for_heading(
  should_use_larger_text_instead_of_uppercase_to_highlight: false,
  base_font_size: none,
  body_leading: leading_for_common_text,
  it,
) = {
  // Resolve heading dimensions from the active text flow so custom base sizes remain proportional.
  let font_size = base_font_size
  let font_weight = "regular"
  let text_style = "normal"
  let should_capitalize = false
  let should_underline = false

  if it.level == 1 {
    font_weight = "bold"
    if should_use_larger_text_instead_of_uppercase_to_highlight {
      font_size = base_font_size * scale_for_larger_text
    } else {
      should_capitalize = true
    }
  } else if it.level == 2 {
    if should_use_larger_text_instead_of_uppercase_to_highlight {
      font_size = base_font_size * scale_for_larger_text
    } else {
      should_capitalize = true
    }
  } else if it.level == 3 {
    font_weight = "bold"
  } else if it.level == 4 {} else if it.level >= 5 {
    text_style = "italic"
  }

  let leading = body_leading * font_size / base_font_size
  let spacing = font_size * spacing_of_one_and_a_half

  return (
    font_size,
    leading,
    spacing,
    should_capitalize,
    font_weight,
    text_style,
    should_underline,
  )
}

#let capitalize_or_underline_if_needed = (
  should_capitalize: false,
  should_underline: false,
  it,
) => {
  if should_capitalize {
    it = upper(it)
  }
  if should_underline {
    it = underline(it)
  }
  it
}

#let format_heading(
  should_use_larger_text_instead_of_uppercase_to_highlight: false,
  it,
) = context {
  // NBR 14724:2024 5.2.2.

  set text(
    font: font_family_for_highlighted_text_state.get(),
  )

  let (
    font_size,
    leading,
    spacing,
    should_capitalize,
    font_weight,
    text_style,
    should_underline,
  ) = get_styling_for_heading(
    should_use_larger_text_instead_of_uppercase_to_highlight: should_use_larger_text_instead_of_uppercase_to_highlight,
    base_font_size: text.size,
    body_leading: par.leading,
    it,
  )

  let text_before_numbering = none
  let text_after_numbering = none
  let column_gutter = measure(sym.dash).width

  set par(
    leading: leading,
    spacing: 0pt,
    first-line-indent: 0pt,
  )
  set text(
    size: font_size,
    weight: font_weight,
    style: text_style,
  )

  if it.supplement == [Apêndice] {
    // NBR 14724:2024 4.2.3.3.
    // Appendixes must have the supplement "APÊNDICE" before its numbering and an em-dash after it.
    text_before_numbering = "Apêndice"
    text_after_numbering = sym.dash.em
    column_gutter = measure(sym.space).width
  } else if it.supplement == [Anexo] {
    // NBR 14724:2024 4.2.3.4.
    // Annexes must have the supplement "ANEXO" before its numbering and an em-dash after it.
    text_before_numbering = "Anexo"
    text_after_numbering = sym.dash.em
    column_gutter = measure(sym.space).width
  }

  let prefix = numbering => capitalize_or_underline_if_needed(
    should_capitalize: should_capitalize,
    should_underline: should_underline,
  )[
    #text_before_numbering
    #counter(heading).display(numbering)
    #text_after_numbering
  ]

  let heading_text = capitalize_or_underline_if_needed(
    should_capitalize: should_capitalize,
    should_underline: should_underline,
    it.body,
  )

  // NBR 14724:2024 5.2.2. Use one physical 1.5-em margin on each side.
  let heading_block_spacing = spacing * 2
  block(
    above: heading_block_spacing,
    below: heading_block_spacing,
    width: 100%,
  )[
    #if it.numbering == none {
      // Headings without numbering should be aligned to the center.
      align(center)[#heading_text]
    } else {
      // For headings with multiple lines, align subsequent lines with the first one.
      grid(
        columns: 2,
        rows: 1,
        // Numbering indicator should be separated from the title by a single space.
        column-gutter: column_gutter,
        prefix(it.numbering), heading_text,
      )
    }
  ]
}

// # Headings. Títulos.

#import "../style.typ": factor_of_heading_block_margin_by_default
#import "validation.typ": (
  require_content, require_font_family, require_non_negative_length, require_non_negative_number, require_one_of,
  require_positive_number, require_text_size,
)

// Register a PDF bookmark without adding a visible heading or reserving layout space.
#let register_pdf_bookmark(body) = {
  require_content(body, "body")
  show heading.where(outlined: false, bookmarked: true): none
  heading(
    level: 1,
    numbering: none,
    outlined: false,
    bookmarked: true,
  )[#body]
}

#let style_heading(
  it,
  heading_font_scale: none,
  heading_emphasis: "uppercase",
  font_size_of_active_text: none,
  line_leading_of_active_flow: none,
  paragraph_spacing_of_active_flow: none,
) = {
  require_content(it, "it")
  require_one_of(heading_emphasis, "heading_emphasis", ("uppercase", "larger"))
  require_positive_number(heading_font_scale, "heading_font_scale")
  require_text_size(font_size_of_active_text, "font_size_of_active_text")
  require_non_negative_length(line_leading_of_active_flow, "line_leading_of_active_flow")
  require_non_negative_length(paragraph_spacing_of_active_flow, "paragraph_spacing_of_active_flow")

  // Resolve heading dimensions from the active text flow so custom base sizes remain proportional.
  let font_size_of_heading = font_size_of_active_text
  let font_weight_of_heading = "regular"
  let text_style_of_heading = "normal"
  let should_capitalize_heading = false
  let should_underline_heading = false

  if it.level == 1 {
    font_weight_of_heading = "bold"
    if heading_emphasis == "larger" {
      font_size_of_heading = font_size_of_active_text * heading_font_scale
    } else {
      should_capitalize_heading = true
    }
  } else if it.level == 2 {
    if heading_emphasis == "larger" {
      font_size_of_heading = font_size_of_active_text * heading_font_scale
    } else {
      should_capitalize_heading = true
    }
  } else if it.level == 3 {
    font_weight_of_heading = "bold"
  } else if it.level >= 5 {
    text_style_of_heading = "italic"
  }

  let scale_of_heading_text_size = font_size_of_heading / font_size_of_active_text
  let line_leading_of_heading = scale_of_heading_text_size * line_leading_of_active_flow
  let paragraph_spacing_of_heading = scale_of_heading_text_size * paragraph_spacing_of_active_flow
  (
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
  body,
  should_capitalize_heading: false,
  should_underline_heading: false,
) => {
  require_content(body, "body")
  require_one_of(should_capitalize_heading, "should_capitalize_heading", (true, false))
  require_one_of(should_underline_heading, "should_underline_heading", (true, false))
  if should_capitalize_heading { body = upper(body) }
  if should_underline_heading { body = underline(body) }
  body
}

#let format_heading(
  it,
  font_family_of_highlighted_text: none,
  heading_font_scale: none,
  heading_emphasis: "uppercase",
  heading_block_margin_scale: factor_of_heading_block_margin_by_default,
) = context {
  // NBR 14724:2024 §5.2.2 and NBR 6024:2012 §4.1(j) guide heading hierarchy and continuation-line alignment; the level-to-style mapping is a project convention.
  require_content(it, "it")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_positive_number(heading_font_scale, "heading_font_scale")
  require_one_of(heading_emphasis, "heading_emphasis", ("uppercase", "larger"))
  require_non_negative_number(heading_block_margin_scale, "heading_block_margin_scale")

  set text(font: font_family_of_highlighted_text)

  let (
    font_size_of_heading,
    line_leading_of_heading,
    paragraph_spacing_of_heading,
    should_capitalize_heading,
    font_weight_of_heading,
    text_style_of_heading,
    should_underline_heading,
  ) = style_heading(
    heading_font_scale: heading_font_scale,
    heading_emphasis: heading_emphasis,
    font_size_of_active_text: text.size,
    line_leading_of_active_flow: par.leading,
    paragraph_spacing_of_active_flow: par.spacing,
    it,
  )

  // NBR 6024:2012 §4.1(c) and NBR 14724:2024 §5.2.2 require one character space after the section indicator; an auto-sized grid track supplies its natural width.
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

  // Project convention: reserve a relative margin above and below each heading, based on its own font size.
  let block_margin_of_heading = font_size_of_heading * heading_block_margin_scale
  block(
    above: block_margin_of_heading,
    below: block_margin_of_heading,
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
      align(center, content_of_heading)
    } else {
      // NBR 14724:2024 §5.2.2: continuation lines align below the first title character.
      grid(
        columns: (auto, auto, 1fr),
        rows: 1,
        column-gutter: 0pt,
        align: top,
        format_numbering_prefix_of_heading(it.numbering), sym.space, content_of_heading,
      )
    }
  ]
}

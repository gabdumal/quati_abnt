// # Headings. Títulos.

#import "validation.typ": (
  require_content, require_font_family, require_non_negative_number, require_one_of, require_positive_integer,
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

#let style_heading_for_level(
  level,
  font_scale_of_heading_text: 1,
) = {
  require_positive_integer(level, "level")
  require_one_of(font_scale_of_heading_text, "font_scale_of_heading_text", (1, 1.083333))

  let scale_of_heading_size = 1
  let font_weight_of_heading = "regular"
  let text_style_of_heading = "normal"
  let should_capitalize_heading = false
  let should_underline_heading = false

  if level == 1 {
    font_weight_of_heading = "bold"
    if font_scale_of_heading_text > 1 {
      scale_of_heading_size = font_scale_of_heading_text
    } else {
      should_capitalize_heading = true
    }
  } else if level == 2 {
    if font_scale_of_heading_text > 1 {
      scale_of_heading_size = font_scale_of_heading_text
    } else {
      should_capitalize_heading = true
    }
  } else if level == 3 {
    font_weight_of_heading = "bold"
  } else if level >= 5 {
    text_style_of_heading = "italic"
  }

  (
    scale_of_heading_size,
    should_capitalize_heading,
    font_weight_of_heading,
    text_style_of_heading,
    should_underline_heading,
  )
}

#let style_heading(
  it,
  font_scale_of_heading_text: 1,
) = {
  require_content(it, "it")
  style_heading_for_level(
    it.level,
    font_scale_of_heading_text: font_scale_of_heading_text,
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

// Apply the level-one heading style to a visible title that is not a semantic heading element.
#let format_primary_heading_text(
  body,
  font_scale_of_heading_text: 1,
) = {
  require_content(body, "body")
  let (
    scale_of_heading_size,
    should_capitalize_heading,
    font_weight_of_heading,
    text_style_of_heading,
    should_underline_heading,
  ) = style_heading_for_level(
    1,
    font_scale_of_heading_text: font_scale_of_heading_text,
  )

  text(
    size: scale_of_heading_size * 1em,
    weight: font_weight_of_heading,
    style: text_style_of_heading,
    format_content_of_heading(
      should_capitalize_heading: should_capitalize_heading,
      should_underline_heading: should_underline_heading,
      body,
    ),
  )
}

#let format_heading(
  it,
  font_family_of_highlighted_text: none,
  font_scale_of_heading_text: 1,
  scale_of_margin_of_heading_block: none,
) = context {
  // NBR 14724:2024 §5.2.2 and NBR 6024:2012 §4.1 define heading hierarchy and continuation alignment; Quati's level-to-style mapping is a project convention.
  require_content(it, "it")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_one_of(font_scale_of_heading_text, "font_scale_of_heading_text", (1, 1.083333))
  require_non_negative_number(scale_of_margin_of_heading_block, "scale_of_margin_of_heading_block")

  set text(font: font_family_of_highlighted_text)

  let (
    scale_of_heading_size,
    should_capitalize_heading,
    font_weight_of_heading,
    text_style_of_heading,
    should_underline_heading,
  ) = style_heading(
    font_scale_of_heading_text: font_scale_of_heading_text,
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

  // NBR 14724:2024 §5.2.2 governs heading-to-text spacing; Quati uses factors 1 (article) and 1.5 (academic work). They scale heading margins, not paragraph leading.
  let block_margin_of_heading = scale_of_heading_size * scale_of_margin_of_heading_block * 1em
  block(
    above: block_margin_of_heading,
    below: block_margin_of_heading,
    width: 100%,
  )[
    #set par(first-line-indent: 0pt)
    #set text(
      size: scale_of_heading_size * 1em,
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

// # Academic-work template. Modelo de trabalho acadêmico.

#import "../common/components/font_family.typ": (
  font_family_of_math_equations, font_family_of_monospaced_text, font_family_of_sans_serif_text,
  font_family_of_serif_text,
)
#import "../common/style.typ": (
  bottom_margin_of_page, font_size_of_document_by_default, inner_margin_of_page, outer_margin_of_page,
  paper_format_of_page, top_margin_of_page,
)
#import "../common/template.typ": template as common_template
#import "../common/components/document_metadata.typ": validate_metadata
#import "../common/components/validation.typ": (
  require_boolean, require_content, require_dictionary, require_font_family, require_positive_integer,
  require_text_size,
)
#import "components/heading.typ": format_heading
#import "components/page.typ": (
  format_header, first_page_number_state, print_on_both_sides_state,
)

#let template(
  doc,

  // Required shared metadata for titles and abstracts.
  metadata: none,

  // Font size.
  base_font_size: font_size_of_document_by_default,

  // Font families.
  font_family_of_common_text: font_family_of_serif_text,
  font_family_of_highlighted_text: font_family_of_sans_serif_text,
  font_family_of_math_text: font_family_of_math_equations,
  font_family_of_monospaced_text: font_family_of_monospaced_text,

  // Whether to use uppercase as typographic highlight.
  highlight_heading_with_larger_text: false,

  // Define whether the document is laid out for presentation on the anverso and verso.
  print_on_both_sides: false,

  // The logical page number assigned to the title page; use the previous volume's final number plus one.
  first_page_number: 1,

  // Whether to number pages and print its number on the header.
  page_numbering_enabled: false,
) = {
  require_content(doc, "doc")
  require_dictionary(metadata, "metadata")
  require_text_size(base_font_size, "base_font_size")
  require_font_family(font_family_of_common_text, "font_family_of_common_text")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_font_family(font_family_of_math_text, "font_family_of_math_text")
  require_font_family(font_family_of_monospaced_text, "font_family_of_monospaced_text")
  require_boolean(
    highlight_heading_with_larger_text,
    "highlight_heading_with_larger_text",
  )
  require_boolean(print_on_both_sides, "print_on_both_sides")
  require_positive_integer(first_page_number, "first_page_number")
  require_boolean(page_numbering_enabled, "page_numbering_enabled")
  validate_metadata(metadata: metadata, profile: "academic_work")

  print_on_both_sides_state.update(print_on_both_sides)
  first_page_number_state.update(first_page_number)
  // ## Page. Página.
  // NBR 14724:2024 §5.1. Mirrored inner and outer margins apply to work presented on the anverso and verso.
  let margins_of_document = if print_on_both_sides {
    (
      top: top_margin_of_page,
      outside: outer_margin_of_page,
      bottom: bottom_margin_of_page,
      inside: inner_margin_of_page,
    )
  } else {
    (
      top: top_margin_of_page,
      right: outer_margin_of_page,
      bottom: bottom_margin_of_page,
      left: inner_margin_of_page,
    )
  }
  set page(
    paper: paper_format_of_page,
    margin: margins_of_document,
    numbering: "1",
    number-align: top + end,
    header: format_header(
      page_numbering_enabled: page_numbering_enabled,
    ),
    footer: none,
  )

  // ### Format. Formatação.
  show heading: it => {
    format_heading(
      highlight_heading_with_larger_text: highlight_heading_with_larger_text,
      it,
    )
  }

  common_template(
    doc,
    metadata: metadata,
    base_font_size: base_font_size,
    font_family_of_common_text: font_family_of_common_text,
    font_family_of_highlighted_text: font_family_of_highlighted_text,
    font_family_of_math_text: font_family_of_math_text,
    font_family_of_monospaced_text: font_family_of_monospaced_text,
    highlight_heading_with_larger_text: highlight_heading_with_larger_text,
  )
}

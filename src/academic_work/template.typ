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
#import "../common/components/document_metadata.typ": validate_metadata_for_document
#import "../common/components/validation.typ": (
  require_boolean, require_content, require_dictionary, require_font_family, require_text_size,
)
#import "components/heading.typ": format_heading_for_academic_work
#import "components/page.typ": format_header_for_document, state_for_odd_page_filtering
#import "../common/components/supplementary_material.typ": (
  state_for_supplement_odd_page_break, state_for_supplement_start_on_new_page,
)

#let template(
  doc,
  //
  // Required shared metadata for titles and abstracts.
  metadata: none,
  //
  // Font size.
  base_font_size: font_size_of_document_by_default,
  //
  // Font families.
  font_family_of_common_text: font_family_of_serif_text,
  font_family_of_highlighted_text: font_family_of_sans_serif_text,
  font_family_of_math_text: font_family_of_math_equations,
  font_family_of_monospaced_text: font_family_of_monospaced_text,
  //
  // Whether to use uppercase as typographic highlight.
  highlight_heading_with_larger_text: false,
  //
  // Whether to print content on the back of pages.
  odd_page_filter_enabled: true,
  //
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
  require_boolean(odd_page_filter_enabled, "odd_page_filter_enabled")
  require_boolean(page_numbering_enabled, "page_numbering_enabled")
  validate_metadata_for_document(metadata: metadata, profile: "academic_work")

  state_for_odd_page_filtering.update(odd_page_filter_enabled)
  state_for_supplement_start_on_new_page.update(true)
  state_for_supplement_odd_page_break.update(not odd_page_filter_enabled)

  // ## Page. Página.
  // NBR 14724:2024 5.1
  // When the document is printed double-sided, the inner margin should be larger than the outer margin
  let margins_of_document = if odd_page_filter_enabled {
    (
      top: top_margin_of_page,
      right: outer_margin_of_page,
      bottom: bottom_margin_of_page,
      left: inner_margin_of_page,
    )
  } else {
    (
      top: top_margin_of_page,
      outside: outer_margin_of_page,
      bottom: bottom_margin_of_page,
      inside: inner_margin_of_page,
    )
  }
  set page(
    paper: paper_format_of_page,
    margin: margins_of_document,
    header: format_header_for_document(
      page_numbering_enabled: page_numbering_enabled,
    ),
  )

  // ### Format. Formatação.
  show heading: it => {
    format_heading_for_academic_work(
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

// # Article template. Modelo de artigo.

#import "../common/components/font_family.typ": (
  font_family_of_math_equations, font_family_of_monospaced_text, font_family_of_sans_serif_text,
  font_family_of_serif_text,
)
#import "../common/components/heading.typ": format_heading_for_document
#import "../common/style.typ": (
  bottom_margin_of_page, font_size_of_document_by_default, inner_margin_of_page, line_leading_of_article_text,
  outer_margin_of_page, paragraph_spacing_of_article_text, top_margin_of_page,
)
#import "../common/template.typ": template as common_template
#import "../common/components/document_metadata.typ": validate_metadata_for_document
#import "../common/components/supplementary_material.typ": (
  state_for_supplement_odd_page_break, state_for_supplement_start_on_new_page,
)
#import "../common/components/validation.typ": (
  require_boolean, require_content, require_dictionary, require_font_family, require_text_size,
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
  // Whether to number pages and print its number on the header.
  page_numbering_enabled: true,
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
  require_boolean(page_numbering_enabled, "page_numbering_enabled")
  validate_metadata_for_document(metadata: metadata, profile: "article")
  state_for_supplement_start_on_new_page.update(false)
  state_for_supplement_odd_page_break.update(false)

  // ## Page. Página.
  set page(
    margin: (
      top: top_margin_of_page,
      right: outer_margin_of_page,
      bottom: bottom_margin_of_page,
      left: inner_margin_of_page,
    ),
    numbering: if page_numbering_enabled { "1" } else { none },
    number-align: top + end,
  )

  // ### Format. Formatação.
  show heading: it => {
    format_heading_for_document(
      highlight_heading_with_larger_text: highlight_heading_with_larger_text,
      it,
    )
  }

  common_template(
    doc,
    metadata: metadata,
    base_font_size: base_font_size,
    line_leading_of_body: line_leading_of_article_text,
    paragraph_spacing_of_body: paragraph_spacing_of_article_text,
    font_family_of_common_text: font_family_of_common_text,
    font_family_of_highlighted_text: font_family_of_highlighted_text,
    font_family_of_math_text: font_family_of_math_text,
    font_family_of_monospaced_text: font_family_of_monospaced_text,
    highlight_heading_with_larger_text: highlight_heading_with_larger_text,
  )
}

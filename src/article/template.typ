#import "../common/components/font_family.typ": font_family_math, font_family_mono, font_family_sans, font_family_serif
#import "../common/components/heading.typ": format_heading
#import "../common/style.typ": base_font_size, margin_bottom, margin_end, margin_start, margin_top, simple_leading_for_common_text
#import "../common/template.typ": template as common_template
#import "../common/components/document_metadata.typ": validate_document_metadata
#import "../common/components/supplementary_material.typ": (
  should_insert_odd_page_break_before_supplementary_material,
  should_start_supplementary_material_on_new_page,
)
#import "../common/components/validation.typ": (
  require_boolean, require_content, require_dictionary, require_font_family, require_text_size,
)

#let template(
  doc,
  //
  // Required shared metadata for titles and abstracts.
  document_metadata: none,
  //
  // Font size.
  base_font_size: base_font_size,
  //
  // Font families.
  font_family_for_common_text: font_family_serif,
  font_family_for_highlighted_text: font_family_sans,
  font_family_for_math_text: font_family_math,
  font_family_for_monospaced_text: font_family_mono,
  //
  // Whether to use uppercase as typographic highlight.
  should_use_larger_text_instead_of_uppercase_to_highlight: false,
  //
  // Whether to number pages and print its number on the header.
  should_number_pages: true,
) = {
  require_content(doc, "doc")
  require_dictionary(document_metadata, "document_metadata")
  require_text_size(base_font_size, "base_font_size")
  require_font_family(font_family_for_common_text, "font_family_for_common_text")
  require_font_family(font_family_for_highlighted_text, "font_family_for_highlighted_text")
  require_font_family(font_family_for_math_text, "font_family_for_math_text")
  require_font_family(font_family_for_monospaced_text, "font_family_for_monospaced_text")
  require_boolean(
    should_use_larger_text_instead_of_uppercase_to_highlight,
    "should_use_larger_text_instead_of_uppercase_to_highlight",
  )
  require_boolean(should_number_pages, "should_number_pages")
  validate_document_metadata(document_metadata: document_metadata, profile: "article")
  should_start_supplementary_material_on_new_page.update(false)
  should_insert_odd_page_break_before_supplementary_material.update(false)

  // ## Page. Página.
  set page(
    margin: (
      top: margin_top,
      right: margin_end,
      bottom: margin_bottom,
      left: margin_start,
    ),
    numbering: if should_number_pages { "1" } else { none },
    number-align: top + end,
  )

  // ### Format. Formatação.
  show heading: it => {
    format_heading(
      should_use_larger_text_instead_of_uppercase_to_highlight: should_use_larger_text_instead_of_uppercase_to_highlight,
      it,
    )
  }

  common_template(
    doc,
    document_metadata: document_metadata,
    base_font_size: base_font_size,
    body_leading: simple_leading_for_common_text,
    font_family_for_common_text: font_family_for_common_text,
    font_family_for_highlighted_text: font_family_for_highlighted_text,
    font_family_for_math_text: font_family_for_math_text,
    font_family_for_monospaced_text: font_family_for_monospaced_text,
    should_use_larger_text_instead_of_uppercase_to_highlight: should_use_larger_text_instead_of_uppercase_to_highlight,
  )
}

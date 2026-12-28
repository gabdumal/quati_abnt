#import "../common/components/font_family.typ": font_family_math, font_family_mono, font_family_sans, font_family_serif
#import "../common/style.typ": base_font_size, margin_bottom, margin_end, margin_start, margin_top, paper_size
#import "../common/template.typ": template as common_template
#import "../common/components/document_metadata.typ": validate_document_metadata
#import "../common/components/validation.typ": (
  require_boolean, require_content, require_dictionary, require_font_family, require_text_size,
)
#import "components/heading.typ": format_heading
#import "components/page.typ": format_header, should_consider_only_odd_pages as should_consider_only_odd_pages_state
#import "../common/components/supplementary_material.typ": (
  should_insert_odd_page_break_before_supplementary_material,
  should_start_supplementary_material_on_new_page,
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
  // Whether to print content on the back of pages.
  should_consider_only_odd_pages: true,
  //
  // Whether to number pages and print its number on the header.
  should_number_pages: false,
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
  require_boolean(should_consider_only_odd_pages, "should_consider_only_odd_pages")
  require_boolean(should_number_pages, "should_number_pages")
  validate_document_metadata(document_metadata: document_metadata, profile: "academic_work")

  should_consider_only_odd_pages_state.update(should_consider_only_odd_pages)
  should_start_supplementary_material_on_new_page.update(true)
  should_insert_odd_page_break_before_supplementary_material.update(not should_consider_only_odd_pages)

  // ## Page. Página.
  // NBR 14724:2024 5.1
  // When the document is printed double-sided, the inner margin should be larger than the outer margin
  let margin = if should_consider_only_odd_pages {
    (
      top: margin_top,
      right: margin_end,
      bottom: margin_bottom,
      left: margin_start,
    )
  } else {
    (
      top: margin_top,
      outside: margin_end,
      bottom: margin_bottom,
      inside: margin_start,
    )
  }
  set page(
    paper: paper_size,
    margin: margin,
    header: format_header(
      should_number_pages: should_number_pages,
    ),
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
    font_family_for_common_text: font_family_for_common_text,
    font_family_for_highlighted_text: font_family_for_highlighted_text,
    font_family_for_math_text: font_family_for_math_text,
    font_family_for_monospaced_text: font_family_for_monospaced_text,
    should_use_larger_text_instead_of_uppercase_to_highlight: should_use_larger_text_instead_of_uppercase_to_highlight,
  )
}

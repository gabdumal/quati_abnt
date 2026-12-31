// # Article profile configuration. Configuração do perfil de artigo.

#import "../common/style.typ": (
  bottom_margin_of_page, factor_of_heading_block_margin_by_default, font_family_of_math_equations,
  font_family_of_math_text, font_family_of_monospaced_text, font_family_of_sans_serif_text, font_family_of_serif_text,
  inner_margin_of_page, outer_margin_of_page, top_margin_of_page,
)
#import "../common/template.typ": configure as configure_common
#import "../common/components/document_metadata.typ": validate_metadata
#import "../common/components/validation.typ": (
  require_boolean, require_content, require_font_family, require_non_negative_length, require_non_negative_number,
  require_one_of, require_positive_number, require_text_size,
)
#import "style.typ": (
  base_font_size_by_default, factor_of_line_leading_of_body_by_default, factor_of_paragraph_spacing_of_body_by_default,
  font_scale_of_larger_text,
)
#import "components/abstract.typ": include_abstracts
#import "components/acknowledgements.typ": include_acknowledgements
#import "components/opening.typ": include_opening
#import "components/people.typ": print_people, print_person


#let configure(
  base_font_size: base_font_size_by_default,
  font_family_of_common_text: font_family_of_serif_text,
  font_family_of_highlighted_text: font_family_of_sans_serif_text,
  font_family_of_math_text: font_family_of_math_text,
  font_family_of_math_equations: font_family_of_math_equations,
  font_family_of_monospaced_text: font_family_of_monospaced_text,
  line_leading_of_body: none,
  paragraph_spacing_of_body: none,
  heading_emphasis: "uppercase",
  heading_font_scale: font_scale_of_larger_text,
  heading_block_margin_scale: factor_of_heading_block_margin_by_default,
  page_numbering_enabled: true,
) = {
  require_text_size(base_font_size, "base_font_size")
  require_font_family(font_family_of_common_text, "font_family_of_common_text")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_font_family(font_family_of_math_text, "font_family_of_math_text")
  require_font_family(font_family_of_math_equations, "font_family_of_math_equations")
  require_font_family(font_family_of_monospaced_text, "font_family_of_monospaced_text")
  require_one_of(heading_emphasis, "heading_emphasis", ("uppercase", "larger"))
  require_boolean(page_numbering_enabled, "page_numbering_enabled")
  require_positive_number(heading_font_scale, "heading_font_scale")
  require_non_negative_number(heading_block_margin_scale, "heading_block_margin_scale")

  if line_leading_of_body == none {
    line_leading_of_body = base_font_size * factor_of_line_leading_of_body_by_default
  }
  if paragraph_spacing_of_body == none {
    paragraph_spacing_of_body = base_font_size * factor_of_paragraph_spacing_of_body_by_default
  }
  require_non_negative_length(line_leading_of_body, "line_leading_of_body")
  require_non_negative_length(paragraph_spacing_of_body, "paragraph_spacing_of_body")

  let common_configuration = configure_common(
    line_leading_of_body: line_leading_of_body,
    paragraph_spacing_of_body: paragraph_spacing_of_body,
    base_font_size: base_font_size,
    font_family_of_common_text: font_family_of_common_text,
    font_family_of_highlighted_text: font_family_of_highlighted_text,
    font_family_of_math_text: font_family_of_math_text,
    font_family_of_math_equations: font_family_of_math_equations,
    font_family_of_monospaced_text: font_family_of_monospaced_text,
    heading_font_scale: heading_font_scale,
    heading_emphasis: heading_emphasis,
    heading_block_margin_scale: heading_block_margin_scale,
  )
  let common_configuration_template = common_configuration.template

  let template = (metadata: none) => doc => {
    require_content(doc, "doc")
    validate_metadata(metadata, profile: "article")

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

    common_configuration_template(metadata: metadata)(doc)
  }

  let include_opening = (authors: none, metadata: none) => include_opening(
    authors: authors,
    metadata: metadata,
    font_family_of_common_text: font_family_of_common_text,
    font_family_of_highlighted_text: font_family_of_highlighted_text,
    line_leading_of_body: line_leading_of_body,
    paragraph_spacing_of_body: paragraph_spacing_of_body,
    heading_emphasis: heading_emphasis,
    heading_font_scale: heading_font_scale,
  )

  let print_people = (people, separator: ", ") => print_people(
    people,
    separator: separator,
    font_family_of_common_text: font_family_of_common_text,
  )

  let print_person = person => print_person(
    person,
    font_family_of_common_text: font_family_of_common_text,
  )

  let components = (
    common_configuration.components
      + (
        include_abstracts: include_abstracts,
        include_acknowledgements: include_acknowledgements,
        include_opening: include_opening,
        print_people: print_people,
        print_person: print_person,
      )
  )

  (
    template: template,
    components: components,
  )
}

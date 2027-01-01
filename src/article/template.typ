// # Article profile configuration. Configuração do perfil de artigo.

#import "../common/style.typ": (
  base_font_size_by_default, bottom_margin_of_page, font_family_of_math_equations, font_family_of_math_text,
  font_family_of_monospaced_text, font_family_of_sans_serif_text, font_family_of_serif_text, inner_margin_of_page,
  outer_margin_of_page, top_margin_of_page,
)
#import "../common/template.typ": configure as configure_common
#import "../common/components/document_metadata.typ": validate_metadata
#import "../common/components/validation.typ": (
  require_boolean, require_content, require_font_family, require_non_negative_length, require_non_negative_number,
  require_one_of, require_text_size,
)
#import "style.typ": (
  line_leading_of_body_by_default, paragraph_spacing_of_body_by_default, scale_of_margin_of_heading_block_by_default,
)
#import "components/abstract.typ": include_abstracts
#import "components/acknowledgements.typ": include_acknowledgements
#import "components/opening.typ": include_opening
#import "components/people.typ": print_people, print_person


#let configure(
  metadata: none,
  base_font_size: base_font_size_by_default,
  font_family_of_common_text: font_family_of_serif_text,
  font_family_of_highlighted_text: font_family_of_sans_serif_text,
  font_family_of_math_text: font_family_of_math_text,
  font_family_of_math_equations: font_family_of_math_equations,
  font_family_of_monospaced_text: font_family_of_monospaced_text,
  line_leading_of_body: line_leading_of_body_by_default,
  paragraph_spacing_of_body: paragraph_spacing_of_body_by_default,
  heading_emphasis: "uppercase",
  scale_of_margin_of_heading_block: scale_of_margin_of_heading_block_by_default,
  page_numbering_enabled: true,
) = {
  validate_metadata(metadata, profile: "article")

  require_text_size(base_font_size, "base_font_size")
  require_font_family(font_family_of_common_text, "font_family_of_common_text")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_font_family(font_family_of_math_text, "font_family_of_math_text")
  require_font_family(font_family_of_math_equations, "font_family_of_math_equations")
  require_font_family(font_family_of_monospaced_text, "font_family_of_monospaced_text")
  require_one_of(heading_emphasis, "heading_emphasis", ("uppercase", "larger"))
  require_boolean(page_numbering_enabled, "page_numbering_enabled")
  require_non_negative_number(scale_of_margin_of_heading_block, "scale_of_margin_of_heading_block")

  require_non_negative_length(line_leading_of_body, "line_leading_of_body")
  require_non_negative_length(paragraph_spacing_of_body, "paragraph_spacing_of_body")

  let common_configuration = configure_common(
    metadata: metadata,
    line_leading_of_body: line_leading_of_body,
    paragraph_spacing_of_body: paragraph_spacing_of_body,
    base_font_size: base_font_size,
    font_family_of_common_text: font_family_of_common_text,
    font_family_of_highlighted_text: font_family_of_highlighted_text,
    font_family_of_math_text: font_family_of_math_text,
    font_family_of_math_equations: font_family_of_math_equations,
    font_family_of_monospaced_text: font_family_of_monospaced_text,
    heading_emphasis: heading_emphasis,
    scale_of_margin_of_heading_block: scale_of_margin_of_heading_block,
  )
  let common_configuration_apply_template = common_configuration.apply
  let font_scale_of_heading_text = common_configuration.font_scale_of_heading_text

  let apply_template = doc => {
    require_content(doc, "doc")

    // NBR 6022:2018 §5.1.2 recommends author curricula in notes. Quati marks them by array index and offsets native explanatory notes by the author count.
    let number_of_author_curriculum_footnotes = metadata.authors.len()
    set footnote(
      numbering: note_number => numbering("1", note_number - number_of_author_curriculum_footnotes),
    )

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

    common_configuration_apply_template(doc)
  }

  let include_opening = metadata => include_opening(
    metadata,
    font_family_of_highlighted_text: font_family_of_highlighted_text,
    font_scale_of_heading_text: font_scale_of_heading_text,
  )

  let print_people = (people, separator: ", ") => print_people(
    people,
    separator: separator,
    font_family_of_highlighted_text: font_family_of_highlighted_text,
  )

  let print_person = person => print_person(
    person,
    font_family_of_highlighted_text: font_family_of_highlighted_text,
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
    apply: apply_template,
    components: components,
  )
}

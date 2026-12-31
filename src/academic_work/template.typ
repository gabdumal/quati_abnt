// # Academic-work profile configuration. Configuração do perfil de trabalho acadêmico.

#import "../common/style.typ": (
  bottom_margin_of_page, factor_of_heading_block_margin_by_default, font_family_of_math_equations,
  font_family_of_math_text, font_family_of_monospaced_text, font_family_of_sans_serif_text, font_family_of_serif_text,
  inner_margin_of_page, outer_margin_of_page, paper_format_of_page, top_margin_of_page,
)
#import "../common/template.typ": configure as configure_common
#import "../common/components/document_metadata.typ": validate_metadata
#import "../common/components/validation.typ": (
  require_boolean, require_content, require_font_family, require_non_negative_length, require_non_negative_number,
  require_one_of, require_positive_integer, require_positive_number, require_text_size,
)
#import "style.typ": (
  base_font_size_by_default, factor_of_line_leading_of_body_by_default, factor_of_paragraph_spacing_of_body_by_default,
  font_scale_of_larger_text,
)
#import "components/epigraph.typ": include_epigraph
#import "components/examiner.typ" as examiner_component
#import "components/heading.typ": pagebreak_before_primary_heading
#import "components/page.typ": format_header
#import "components/people.typ": print_people, print_person
#import "pages/external/cover.typ": include_page_for_cover
#import "pages/post_textual/glossary.typ": include_page_for_glossary
#import "pages/pre_textual/abstract.typ": include_page_for_abstract
#import "pages/pre_textual/acknowledgments.typ": include_page_for_acknowledgments
#import "pages/pre_textual/approval_page.typ": include_page_for_approval
#import "pages/pre_textual/cataloging_in_publication.typ": include_page_for_cataloging_in_publication
#import "pages/pre_textual/custom_cataloging_in_publication.typ": include_page_for_custom_cataloging_in_publication
#import "pages/pre_textual/dedication.typ": include_page_for_dedication
#import "pages/pre_textual/epigraph.typ": include_page_for_epigraph
#import "pages/pre_textual/errata.typ": include_page_for_errata
#import "pages/pre_textual/list_of_abbreviations.typ": include_page_for_list_of_abbreviations
#import "pages/pre_textual/list_of_figures.typ": include_page_for_list_of_figures
#import "pages/pre_textual/list_of_symbols.typ": include_page_for_list_of_symbols
#import "pages/pre_textual/list_of_tables.typ": include_page_for_list_of_tables
#import "pages/pre_textual/outline.typ": include_page_for_outline
#import "pages/pre_textual/title_page.typ": include_page_for_title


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
  print_on_both_sides: false,
  first_page_number: 1,
  page_numbering_enabled: false,
) = {
  require_text_size(base_font_size, "base_font_size")
  require_font_family(font_family_of_common_text, "font_family_of_common_text")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_font_family(font_family_of_math_text, "font_family_of_math_text")
  require_font_family(font_family_of_math_equations, "font_family_of_math_equations")
  require_font_family(font_family_of_monospaced_text, "font_family_of_monospaced_text")
  require_one_of(heading_emphasis, "heading_emphasis", ("uppercase", "larger"))
  require_boolean(print_on_both_sides, "print_on_both_sides")
  require_positive_integer(first_page_number, "first_page_number")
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

  let font_size_of_larger_text = base_font_size * heading_font_scale
  let scale_of_larger_text = font_size_of_larger_text / base_font_size
  let line_leading_of_larger_text = line_leading_of_body * scale_of_larger_text
  let paragraph_spacing_of_larger_text = paragraph_spacing_of_body * scale_of_larger_text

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
    content_before_heading: pagebreak_before_primary_heading.with(
      print_on_both_sides: print_on_both_sides,
    ),
  )
  let common_configuration_template = common_configuration.template

  let template = (metadata: none) => doc => {
    require_content(doc, "doc")
    validate_metadata(metadata, profile: "academic_work")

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
        font_family_of_common_text: font_family_of_common_text,
        page_numbering_enabled: page_numbering_enabled,
        print_on_both_sides: print_on_both_sides,
      ),
      footer: none,
    )

    common_configuration_template(metadata: metadata)(doc)
  }

  // Page functions are partially applied to immutable profile settings; only page-number visibility remains stateful because it changes while pages are composed.
  let pages = (
    include_page_for_cover: include_page_for_cover.with(
      font_family_of_highlighted_text: font_family_of_highlighted_text,
      print_on_both_sides: print_on_both_sides,
    ),
    include_page_for_title: include_page_for_title.with(
      font_family_of_highlighted_text: font_family_of_highlighted_text,
      first_page_number: first_page_number,
    ),
    include_page_for_cataloging_in_publication: include_page_for_cataloging_in_publication.with(
      font_family_of_highlighted_text: font_family_of_highlighted_text,
      first_page_number: first_page_number,
    ),
    include_page_for_custom_cataloging_in_publication: include_page_for_custom_cataloging_in_publication.with(
      font_family_of_highlighted_text: font_family_of_highlighted_text,
      first_page_number: first_page_number,
    ),
    include_page_for_approval: include_page_for_approval.with(
      font_family_of_highlighted_text: font_family_of_highlighted_text,
      heading_emphasis: heading_emphasis,
      font_size_of_larger_text: font_size_of_larger_text,
      line_leading_of_larger_text: line_leading_of_larger_text,
      paragraph_spacing_of_larger_text: paragraph_spacing_of_larger_text,
      paragraph_spacing_of_body: paragraph_spacing_of_body,
      print_on_both_sides: print_on_both_sides,
    ),
    include_page_for_outline: include_page_for_outline.with(
      font_family_of_highlighted_text: font_family_of_highlighted_text,
      heading_emphasis: heading_emphasis,
      heading_font_scale: heading_font_scale,
      print_on_both_sides: print_on_both_sides,
    ),
    include_page_for_list_of_figures: include_page_for_list_of_figures.with(
      font_family_of_common_text: font_family_of_common_text,
      print_on_both_sides: print_on_both_sides,
    ),
    include_page_for_list_of_tables: include_page_for_list_of_tables.with(
      font_family_of_common_text: font_family_of_common_text,
      print_on_both_sides: print_on_both_sides,
    ),
    include_page_for_list_of_abbreviations: include_page_for_list_of_abbreviations.with(
      print_on_both_sides: print_on_both_sides,
    ),
    include_page_for_list_of_symbols: include_page_for_list_of_symbols.with(
      print_on_both_sides: print_on_both_sides,
    ),
    include_page_for_abstract: include_page_for_abstract.with(
      print_on_both_sides: print_on_both_sides,
    ),
    include_page_for_acknowledgments: include_page_for_acknowledgments.with(
      print_on_both_sides: print_on_both_sides,
    ),
    include_page_for_dedication: include_page_for_dedication.with(
      print_on_both_sides: print_on_both_sides,
    ),
    include_page_for_epigraph: include_page_for_epigraph.with(
      print_on_both_sides: print_on_both_sides,
    ),
    include_page_for_errata: include_page_for_errata.with(
      print_on_both_sides: print_on_both_sides,
    ),
    include_page_for_glossary: include_page_for_glossary.with(
      print_on_both_sides: print_on_both_sides,
    ),
  )

  let components = (
    common_configuration.components
      + (
        include_epigraph: include_epigraph,
        print_examiner: examiner_component.print_examiner.with(
          paragraph_spacing: paragraph_spacing_of_body,
        ),
        print_people: print_people,
        print_person: print_person,
      )
  )

  (
    template: template,
    components: components,
    pages: pages,
  )
}

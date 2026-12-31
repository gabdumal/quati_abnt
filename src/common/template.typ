// # Template configuration. Configuração do modelo.

#import "../quotes/main.typ": configure as configure_quotes
#import "components/abstract.typ": include_abstract
#import "components/document_metadata.typ": metadata_for_language_tag, validate_metadata
#import "components/equation.typ": equation
#import "components/figure.typ": format_figure
#import "components/foreign_language.typ": foreign_language
#import "components/gender.typ": ending_for_gender
#import "components/glossary.typ": include_glossary
#import "components/heading.typ": format_heading
#import "components/source.typ": source_for_author_created_content
#import "components/table.typ": format_table
#import "components/terms.typ": term_from_list
#import "components/text.typ": capitalize_first_letter
#import "components/title.typ": content_for_title
#import "components/validation.typ": (
  require_content, require_font_family, require_function, require_non_negative_length, require_non_negative_number,
  require_one_of, require_positive_number, require_text_size,
)
#import "style.typ": (
  factor_of_heading_block_margin_by_default, first_line_indent_of_body_paragraphs, indentation_of_nested_list_items,
  line_leading_of_bibliography_entries, paper_format_of_page, vertical_spacing_between_bibliography_entries,
)


#let configure(
  line_leading_of_body: none,
  paragraph_spacing_of_body: none,
  base_font_size: none,
  font_family_of_common_text: none,
  font_family_of_highlighted_text: none,
  font_family_of_math_text: none,
  font_family_of_math_equations: none,
  font_family_of_monospaced_text: none,
  heading_font_scale: none,
  heading_emphasis: "uppercase",
  heading_block_margin_scale: factor_of_heading_block_margin_by_default,
  content_before_heading: none,
) = {
  require_text_size(base_font_size, "base_font_size")
  require_non_negative_length(line_leading_of_body, "line_leading_of_body")
  require_non_negative_length(paragraph_spacing_of_body, "paragraph_spacing_of_body")
  require_font_family(font_family_of_common_text, "font_family_of_common_text")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_font_family(font_family_of_math_text, "font_family_of_math_text")
  require_font_family(font_family_of_math_equations, "font_family_of_math_equations")
  require_font_family(font_family_of_monospaced_text, "font_family_of_monospaced_text")
  require_one_of(heading_emphasis, "heading_emphasis", ("uppercase", "larger"))
  require_positive_number(heading_font_scale, "heading_font_scale")
  require_non_negative_number(heading_block_margin_scale, "heading_block_margin_scale")
  if content_before_heading != none {
    require_function(content_before_heading, "content_before_heading")
  }

  let apply_template = (doc, metadata: none) => {
    require_content(doc, "doc")
    validate_metadata(metadata)

    // ## Document metadata and language. Metadados e idioma do documento.
    let settings_of_main_language = metadata_for_language_tag(metadata.main_language.language)

    set document(
      title: content_for_title(metadata_of_title: metadata.main_language),
    )

    set text(
      lang: settings_of_main_language.lang,
      region: settings_of_main_language.region,
      script: settings_of_main_language.script,
      font: font_family_of_common_text,
      size: base_font_size,
      hyphenate: true,
    )
    show raw: set text(font: font_family_of_monospaced_text)
    show math.equation: set text(font: font_family_of_math_equations)
    show heading: set text(size: base_font_size)
    show title: set text(size: base_font_size)

    // ## Page. Página.
    set page(paper: paper_format_of_page)

    // ## Paragraphs. Parágrafos.
    set par(
      first-line-indent: (amount: first_line_indent_of_body_paragraphs, all: true),
      leading: line_leading_of_body,
      spacing: paragraph_spacing_of_body,
      justify: true,
    )

    // ## Bibliography. Referências.
    show bibliography: it => {
      set par(
        first-line-indent: 0pt,
        leading: line_leading_of_bibliography_entries,
        spacing: vertical_spacing_between_bibliography_entries,
        justify: false,
      )
      it
    }

    // ## Headings. Títulos.
    set heading(numbering: "1.1")
    show heading: set heading(supplement: "Subseção")
    show heading.where(level: 1): set heading(supplement: "Seção")
    show heading: it => {
      let heading_prefix = if content_before_heading == none {
        []
      } else {
        content_before_heading(it)
      }
      (
        heading_prefix
          + format_heading(
            font_family_of_highlighted_text: font_family_of_highlighted_text,
            heading_font_scale: heading_font_scale,
            heading_emphasis: heading_emphasis,
            heading_block_margin_scale: heading_block_margin_scale,
            it,
          )
      )
    }

    // ## Lists. Listas.
    set list(indent: indentation_of_nested_list_items)
    show list: it => {
      set list(indent: 0em)
      it
    }
    set enum(indent: indentation_of_nested_list_items, numbering: "a)")
    show enum: it => {
      set enum(indent: 0em)
      it
    }

    // ## Equations. Equações.
    set math.equation(numbering: "(1.1)", supplement: "Equação")

    // ## Figures. Figuras.
    set figure.caption(position: top, separator: [ #sym.dash.em ])

    // ## Quotes. Citações.
    configure_quotes()(doc)
  }

  let template = (
    metadata: none,
  ) => doc => apply_template(
    doc,
    metadata: metadata,
  )

  let configured_components = (
    capitalize_first_letter: capitalize_first_letter,
    ending_for_gender: ending_for_gender,
    equation: equation,
    format_figure: format_figure,
    format_table: format_table,
    foreign_language: foreign_language,
    include_abstract: include_abstract,
    include_glossary: include_glossary,
    source_for_author_created_content: source_for_author_created_content,
    term_from_list: term_from_list,
  )

  (
    template: template,
    components: configured_components,
  )
}

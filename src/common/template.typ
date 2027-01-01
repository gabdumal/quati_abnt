// # Template configuration. Configuração do modelo.

#import "components/abstract.typ": include_abstract
#import "components/breakable.typ": breakable as breakable_component
#import "components/document_metadata.typ": metadata_for_language_tag, validate_metadata
#import "components/equation.typ": equation
#import "components/illustration.typ": illustration as illustration_component
#import "components/foreign_language.typ": foreign_language
#import "components/gender.typ": ending_for_gender
#import "components/glossary.typ": include_glossary
#import "components/heading.typ": format_heading
#import "components/source.typ": source_for_author_created_content as source_for_author_created_content_component
#import "components/table.typ": format_table
#import "components/terms.typ": term_from_list
#import "components/text.typ": capitalize_first_letter
#import "components/title.typ": content_for_title
#import "components/validation.typ": (
  require_content, require_dictionary_fields, require_font_family, require_function, require_non_negative_length,
  require_non_negative_number, require_one_of, require_text_size,
)
#import "style.typ": (
  base_font_size_by_default, first_line_indent_of_body_paragraphs, indentation_of_nested_list_items,
  line_leading_of_simple_text, paper_format_of_page, paragraph_spacing_of_simple_text, spacing_equal_to_empty_line,
)


#let configure(
  metadata: none,
  line_leading_of_body: line_leading_of_simple_text,
  paragraph_spacing_of_body: paragraph_spacing_of_simple_text,
  base_font_size: base_font_size_by_default,
  font_family_of_common_text: none,
  font_family_of_highlighted_text: none,
  font_family_of_math_text: none,
  font_family_of_math_equations: none,
  font_family_of_monospaced_text: none,
  heading_emphasis: "uppercase",
  scale_of_margin_of_heading_block: none,
  content_before_heading: none,
) = {
  validate_metadata(metadata)
  require_dictionary_fields(metadata, "metadata", ("year",))
  require_content(metadata.year, "metadata.year")

  require_text_size(base_font_size, "base_font_size")
  require_non_negative_length(line_leading_of_body, "line_leading_of_body")
  require_non_negative_length(paragraph_spacing_of_body, "paragraph_spacing_of_body")
  require_font_family(font_family_of_common_text, "font_family_of_common_text")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_font_family(font_family_of_math_text, "font_family_of_math_text")
  require_font_family(font_family_of_math_equations, "font_family_of_math_equations")
  require_font_family(font_family_of_monospaced_text, "font_family_of_monospaced_text")
  require_one_of(heading_emphasis, "heading_emphasis", ("uppercase", "larger"))
  require_non_negative_number(scale_of_margin_of_heading_block, "scale_of_margin_of_heading_block")
  // Resolve the heading size only after validating the user's emphasis choice; this scale is internal.
  let font_scale_of_heading_text = if heading_emphasis == "larger" { 1.083333 } else { 1 }
  if content_before_heading != none {
    require_function(content_before_heading, "content_before_heading")
  }

  let apply_template = doc => {
    require_content(doc, "doc")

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
    // Keep native figure and equation floats at the document's effective paragraph rhythm.
    set place(clearance: paragraph_spacing_of_body)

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
        leading: line_leading_of_simple_text,
        spacing: spacing_equal_to_empty_line,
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
            font_scale_of_heading_text: font_scale_of_heading_text,
            scale_of_margin_of_heading_block: scale_of_margin_of_heading_block,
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

    doc
  }

  // ## Metadata-bound components. Componentes vinculados aos metadados.
  let source_for_author_created_content = (
    year: auto,
    capitalize: false,
  ) => source_for_author_created_content_component(
    year: year,
    capitalize: capitalize,
    metadata_year: metadata.year,
  )

  // Resolve `auto` here, where document metadata is available. The renderer
  // receives either source content or `none`; it never invents a source itself.
  let resolve_illustration_source = source => {
    if source == auto {
      source_for_author_created_content() + sym.dot.basic
    } else {
      source
    }
  }

  let illustration = (
    body,
    width: none,
    note: none,
    source: auto,
  ) => illustration_component(
    body,
    width: width,
    note: note,
    source: resolve_illustration_source(source),
  )

  let components = (
    breakable: breakable_component,
    capitalize_first_letter: capitalize_first_letter,
    ending_for_gender: ending_for_gender,
    equation: (
      body,
      placement: none,
      width: auto,
    ) => equation(
      body,
      placement: placement,
      width: width,
      font_family_of_math_text: font_family_of_math_text,
    ),
    illustration: illustration,
    format_table: format_table,
    foreign_language: foreign_language,
    include_abstract: include_abstract,
    include_glossary: include_glossary,
    source_for_author_created_content: source_for_author_created_content,
    term_from_list: term_from_list,
  )

  (
    apply: apply_template,
    components: components,
    // Keep the resolved scale internal; callers choose `heading_emphasis`, not a numeric multiplier.
    font_scale_of_heading_text: font_scale_of_heading_text,
  )
}

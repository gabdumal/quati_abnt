// # Template. Modelo.


#import "components/font_family.typ": (
  font_family_of_common_text_state, font_family_of_highlighted_text_state, font_family_of_math_equations,
  font_family_of_math_text_state, font_family_of_monospaced_text, font_family_of_monospaced_text_state,
  font_family_of_sans_serif_text, font_family_of_serif_text,
)
#import "components/heading.typ": format_heading
#import "components/document_metadata.typ": metadata_for_language_tag
#import "components/title.typ": content_for_title
#import "components/validation.typ": (
  require_boolean, require_content, require_dictionary_fields, require_font_family, require_text_size,
)
#import "../quotes/main.typ": configure as configure_quotes
#import "style.typ": (
  first_line_indent_of_body_paragraphs, font_size_of_document_by_default, indentation_of_nested_list_items,
  line_leading_of_academic_work_text, line_leading_of_bibliography_entries, paper_format_of_page,
  paragraph_spacing_of_academic_work_text, vertical_spacing_between_bibliography_entries,
)


#let highlight_heading_with_larger_text_state = state(
  "quati_abnt_highlight_heading_with_larger_text",
  true,
)

#let template(
  doc,

  // Shared document metadata. Profile templates validate profile-specific requirements.
  metadata: none,

  // Base font size, profile-specific paragraph line leading and paragraph spacing.
  base_font_size: font_size_of_document_by_default,
  line_leading_of_body: line_leading_of_academic_work_text,
  paragraph_spacing_of_body: paragraph_spacing_of_academic_work_text,

  // Font families.
  font_family_of_common_text: font_family_of_serif_text,
  font_family_of_highlighted_text: font_family_of_sans_serif_text,
  font_family_of_math_text: font_family_of_math_equations,
  font_family_of_monospaced_text: font_family_of_monospaced_text,

  // Whether to use uppercase as typographic highlight.
  highlight_heading_with_larger_text: false,
) = {
  require_content(doc, "doc")
  require_dictionary_fields(metadata, "metadata", ("main_language", "foreign_languages"))
  require_text_size(base_font_size, "base_font_size")
  require_font_family(font_family_of_common_text, "font_family_of_common_text")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_font_family(font_family_of_math_text, "font_family_of_math_text")
  require_font_family(font_family_of_monospaced_text, "font_family_of_monospaced_text")
  require_boolean(
    highlight_heading_with_larger_text,
    "highlight_heading_with_larger_text",
  )

  font_family_of_common_text_state.update(font_family_of_common_text)
  font_family_of_highlighted_text_state.update(font_family_of_highlighted_text)
  font_family_of_math_text_state.update(font_family_of_math_text)
  font_family_of_monospaced_text_state.update(font_family_of_monospaced_text)

  highlight_heading_with_larger_text_state.update(
    highlight_heading_with_larger_text,
  )

  // ## Document metadata and language. Metadados e idioma do documento.
  let settings_of_main_language = metadata_for_language_tag(language_tag: metadata.main_language.language)

  // Typst's native document title is the single semantic source of truth. All visible title copies use print_title, which selects language treatment from metadata.
  set document(
    title: content_for_title(
      metadata_of_title: metadata.main_language,
    ),
  )

  set text(
    lang: settings_of_main_language.lang,
    region: settings_of_main_language.region,
    script: settings_of_main_language.script,
    font: font_family_of_common_text,
    size: base_font_size,
    hyphenate: true,
  )
  show raw: set text(
    font: font_family_of_monospaced_text,
  )
  show math.equation: set text(
    font: font_family_of_math_text,
  )
  show heading: set text(
    size: base_font_size,
  )
  show title: set text(
    size: base_font_size,
  )

  // ## Page. Página.
  set page(
    paper: paper_format_of_page,
  )

  // ## Paragraphs. Parágrafos.
  set par(
    first-line-indent: (
      amount: first_line_indent_of_body_paragraphs,
      all: true,
    ),
    leading: line_leading_of_body,
    spacing: paragraph_spacing_of_body,
    justify: true,
  )

  // ## Bibliography. Referências.
  show bibliography: it => context {
    let bibliography_title = bibliography.title

    // Keep profile spacing at the list boundaries while using the inner paragraph spacing as the bibliography grid gutter.
    let format_bibliography_entries = (entries, spacing_above: auto) => block(
      above: spacing_above,
      below: auto,
      width: 100%,
      {
        set par(
          first-line-indent: 0pt,
          leading: line_leading_of_bibliography_entries,
          spacing: vertical_spacing_between_bibliography_entries,
          justify: false,
        )
        entries
      },
    )

    if bibliography_title == auto {
      {
        show heading.where(level: 1): set par(
          leading: line_leading_of_body,
          spacing: paragraph_spacing_of_body,
        )
        // The native heading supplies the outer spacing before the wrapped list.
        format_bibliography_entries(it, spacing_above: 0pt)
      }
    } else if bibliography_title == none {
      format_bibliography_entries(it)
    } else {
      heading(level: 1, numbering: none)[#bibliography_title]
      {
        show heading.where(level: 1): none
        format_bibliography_entries(it)
      }
    }
  }

  // ## Headings. Seções e subseções.
  set heading(
    numbering: "1.1",
  )
  show heading: set heading(
    supplement: "Subseção",
  )
  show heading.where(level: 1): set heading(
    supplement: "Seção",
  )

  // ## Lists. Listas.
  set list(
    indent: indentation_of_nested_list_items,
  )
  show list: it => {
    set list(indent: 0em)
    it
  }
  set enum(
    indent: indentation_of_nested_list_items,
    numbering: "a)",
  )
  show enum: it => {
    set enum(indent: 0em)
    it
  }

  // ## Equations. Equações.
  // Project default: use Typst's `(1.1)` equation-numbering pattern. NBR 14724:2024 §5.7 recommends numbering when necessary but does not prescribe this pattern.
  set math.equation(
    numbering: "(1.1)",
    supplement: "Equação",
  )

  // ## Figures. Figuras.
  // NBR 14724:2024 §5.8.
  set figure.caption(
    // The caption of a figure should be on top of the figure.
    position: top,
    // The indicator and numbering of the figure should be separated by a em-dash from the following caption text.
    separator: [ #sym.dash.em ],
  )

  // ## Quotes. Citações.
  configure_quotes()(doc)
}

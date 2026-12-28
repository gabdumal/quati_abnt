// # Template. Modelo.

#import "components/figure.typ": figure_with_spacing_around
#import "components/font_family.typ": (
  base_font_size_state, font_family_for_common_text_state, font_family_for_highlighted_text_state,
  font_family_for_math_text_state, font_family_for_monospaced_text_state, font_family_math, font_family_mono,
  font_family_sans, font_family_serif,
)
#import "components/heading.typ": format_heading
#import "components/document_metadata.typ": parse_language_tag
#import "components/title.typ": get_title_content
#import "components/validation.typ": (
  require_boolean, require_content, require_dictionary_fields, require_font_family, require_text_size,
)
#import "components/quote.typ": format_quote
#import "style.typ": (
  base_font_size, indentation_for_paragraphs, indentation_for_subparagraphs, leading_for_common_text, paper_size,
  simple_leading_for_smaller_text, simple_spacing_for_smaller_text, spacing_for_common_text,
)


#let should_use_larger_text_instead_of_uppercase_to_highlight_state = state(
  "quati_abnt_should_use_larger_text_instead_of_uppercase_to_highlight",
  true,
)


#let template(
  doc,
  //
  // Shared document metadata. Profile templates validate profile-specific requirements.
  document_metadata: none,
  //
  // Base font size.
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
) = {
  require_content(doc, "doc")
  require_dictionary_fields(document_metadata, "document_metadata", ("main_language", "foreign_languages"))
  require_text_size(base_font_size, "base_font_size")
  require_font_family(font_family_for_common_text, "font_family_for_common_text")
  require_font_family(font_family_for_highlighted_text, "font_family_for_highlighted_text")
  require_font_family(font_family_for_math_text, "font_family_for_math_text")
  require_font_family(font_family_for_monospaced_text, "font_family_for_monospaced_text")
  require_boolean(
    should_use_larger_text_instead_of_uppercase_to_highlight,
    "should_use_larger_text_instead_of_uppercase_to_highlight",
  )

  font_family_for_common_text_state.update(font_family_for_common_text)
  font_family_for_highlighted_text_state.update(font_family_for_highlighted_text)
  font_family_for_math_text_state.update(font_family_for_math_text)
  font_family_for_monospaced_text_state.update(font_family_for_monospaced_text)

  should_use_larger_text_instead_of_uppercase_to_highlight_state.update(
    should_use_larger_text_instead_of_uppercase_to_highlight,
  )
  base_font_size_state.update(base_font_size)

  // ## Document metadata and language. Metadados e idioma do documento.
  let language = parse_language_tag(language_tag: document_metadata.main_language.language)
  // Typst's native document title is the single semantic source of truth.
  // All visible title copies use print_title, which selects language treatment from metadata.
  set document(title: get_title_content(title_language_metadata: document_metadata.main_language))
  set text(
    lang: language.lang,
    region: language.region,
    script: language.script,
    font: font_family_for_common_text,
    size: base_font_size,
    hyphenate: true,
  )

  // ## Page. Página.
  set page(
    paper: paper_size,
  )
  show raw: set text(
    font: font_family_for_monospaced_text,
  )
  show math.equation: set text(
    font: font_family_for_math_text,
  )
  show heading: set text(
    size: base_font_size,
  )
  show title: set text(
    size: base_font_size,
  )

  // ## Paragraphs. Parágrafos.
  set par(
    first-line-indent: (
      amount: indentation_for_paragraphs,
      all: true,
    ),
    leading: leading_for_common_text,
    spacing: spacing_for_common_text,
    justify: true,
  )

  // ## Headings. Seções e subseções.
  // NBR 6024:2012: these semantics are shared by both document profiles.
  set heading(
    numbering: "1.1",
  )
  show heading: set heading(
    supplement: "Subseção",
  )
  show heading.where(level: 1): set heading(
    supplement: "Seção",
  )
  show heading.where(level: 2): set heading(
    supplement: "Subseção",
  )

  // ## Lists. Listas.
  set list(
    indent: indentation_for_subparagraphs,
  )
  show list: it => {
    set list(indent: 0em)
    it
  }
  set enum(
    indent: indentation_for_subparagraphs,
    numbering: "a)",
  )
  show enum: it => {
    set enum(indent: 0em)
    it
  }

  // ## Equations. Equações.
  // NBR 14724:2024 5.7
  set math.equation(
    numbering: "(1.1)",
    supplement: "Equação",
  )

  // ## Figures. Figuras.
  // NBR 14724:2024 5.8
  set figure.caption(
    // The caption of a figure should be on top of the figure
    position: top,
    // The indicator and numbering of the figure should be separated by a em-dash from the following caption text
    separator: [ #sym.dash.em ],
  )

  // ## Quotes. Citações.
  // NBR 10520:2023 7.1.1
  show quote: it => {
    // Long quotes (more than 3 lines) should be blocks.
    if it.block {
      format_quote(it)
    } else {
      it
    }
  }

  doc
}

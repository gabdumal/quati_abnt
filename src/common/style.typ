// # Style. Estilo.

// ## Paper format and margins. Formato de papel e margens.
// NBR 14724:2024 §5.1: A4 with 3 cm top/inner and 2 cm bottom/outer margins; mirror them for verso pages.
#let paper_format_of_page = "a4"
#let top_margin_of_page = 3.0cm
#let bottom_margin_of_page = 2.0cm
#let inner_margin_of_page = 3.0cm
#let outer_margin_of_page = 2.0cm


// ## Base typography. Tipografia-base.
// NBR 14724:2024 §5.1 recommends 12 pt. This is the only default absolute text size; related dimensions use `em`.
#let base_font_size_by_default = 12pt

// ## Indentation. Recuos.
// Project convention: NBR 14724:2024 does not prescribe a first-line paragraph indent.
#let first_line_indent_of_body_paragraphs = 1.25cm
#let indentation_of_nested_list_items = first_line_indent_of_body_paragraphs


// ## Font families. Famílias tipográficas.
// Project defaults: the cited ABNT standards do not prescribe these font families.
#let font_family_of_sans_serif_text = "Liberation Sans"
#let font_family_of_serif_text = "Liberation Serif"
#let font_family_of_monospaced_text = "Liberation Mono"
#let font_family_of_math_text = "New Computer Modern"
#let font_family_of_math_equations = "New Computer Modern Math"


// ## Shared font scale. Escala de fonte compartilhada.
#let font_size_of_common_text = 1em
// NBR 14724:2024 §5.1 calls for smaller, uniform text in specified elements; the 0.916667 scale is a project choice.
#let font_scale_of_smaller_text = 0.916667
#let font_size_of_smaller_text = font_scale_of_smaller_text * 1em


// ## Simple text rhythm. Ritmo de texto simples.

// Typst's default `par.leading` is 0.65em. Quati uses the same default for paragraph spacing; both remain independently configurable.
#let line_leading_of_simple_text = 0.65em
#let paragraph_spacing_of_simple_text = 0.65em

// NBR 6023:2025 §6.3 requires one blank single-spaced line between references. Quati uses 1em and does not add leading.
#let spacing_equal_to_empty_line = 1em


// ## Block margins. Margens de blocos.
#let scale_of_margin_of_common_block_by_default = 0.65
#let margin_of_block_of_common_text = scale_of_margin_of_common_block_by_default * 1em

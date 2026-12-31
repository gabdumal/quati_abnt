// # Style. Estilo.

// ## Paper format and margins. Formato de papel e margens.
// NBR 14724:2024 §5.1: A4; 3 cm top/left and 2 cm bottom/right on the front, mirrored for the reverse.
#let paper_format_of_page = "a4"
#let top_margin_of_page = 3.0cm
#let bottom_margin_of_page = 2.0cm
#let inner_margin_of_page = 3.0cm
#let outer_margin_of_page = 2.0cm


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
// NBR 14724:2024 §5.1 requires smaller, uniform text for specified elements, but gives no exact point size. The 0.916667 factor is the package convention for that relative size.
#let font_scale_of_smaller_text = 0.916667
#let font_size_of_common_text = 1em
#let font_size_of_smaller_text = font_scale_of_smaller_text * font_size_of_common_text


// ## Shared line-spacing scale. Escala compartilhada de entrelinha.
// Typst's default `par.leading` is 0.65 em; profiles use this ratio as their simple-spacing baseline. Natural font metrics remain active, so this does not guarantee a font-independent baseline distance.
#let factor_of_simple_line_leading = 0.65
#let factor_of_simple_paragraph_spacing = 0.65
#let line_leading_of_common_text = font_size_of_common_text * factor_of_simple_line_leading
#let paragraph_spacing_of_common_text = font_size_of_common_text * factor_of_simple_paragraph_spacing
#let line_leading_of_smaller_text = font_size_of_smaller_text * factor_of_simple_line_leading
#let paragraph_spacing_of_smaller_text = font_size_of_smaller_text * factor_of_simple_paragraph_spacing


// ## Bibliography spacing. Espaçamento da bibliografia.
// NBR 6023:2025 §6.3: references use simple line spacing and one blank simple-spaced line between entries.
#let line_leading_of_bibliography_entries = font_size_of_common_text * factor_of_simple_line_leading
#let vertical_spacing_between_bibliography_entries = font_size_of_common_text


// ## Block margins. Margens de blocos.
// These are project layout conventions, independent of line-spacing factors.
#let factor_of_heading_block_margin_by_default = 1
#let factor_of_larger_block_margin_by_default = 0.75
#let factor_of_common_block_margin_by_default = 0.75
#let factor_of_smaller_block_margin_by_default = 0.5
#let block_margin_of_larger_text = font_size_of_common_text * factor_of_larger_block_margin_by_default
#let block_margin_of_common_text = font_size_of_common_text * factor_of_common_block_margin_by_default
#let block_margin_of_smaller_text = font_size_of_smaller_text * factor_of_smaller_block_margin_by_default

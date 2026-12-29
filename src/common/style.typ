// # Style. Estilo.

// ## Paper format and margins. Formato de papel e margens.
// NBR 14724:2024 5.1: A4; 3 cm top/left and 2 cm bottom/right on the front, mirrored for the reverse.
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
#let font_family_of_math_equations = "New Computer Modern Math"
#let font_family_of_math_text = "New Computer Modern"

// ## Font sizes. Tamanhos de fonte.
// NBR 14724:2024 5.1 recommends 12 pt for the text.
#let font_size_of_document_by_default = 12pt
// Project convention: the standard requires a progressive hierarchy, not this exact scale.
#let font_scale_of_larger_text = 1.083333
// NBR 14724:2024 5.1 requires smaller, uniform text for specified elements, but gives no exact point size.
// The 0.916667 factor is the package convention for that relative size.
#let font_scale_of_smaller_text = 0.916667
#let font_size_of_larger_text = font_scale_of_larger_text * 1em
#let font_size_of_common_text = 1em
// NBR 14724:2024 5.1: smaller, uniform size applies to long quotations, footnotes, page numbers, CIP data, and illustration/table sources and legends.
// References require simple spacing under 5.2, but 5.1 does not require them to use smaller type.
#let font_size_of_smaller_text = font_scale_of_smaller_text * 1em

// ## Line and paragraph spacing. Entrelinha e espaçamento entre parágrafos.
// `leading` measures from the bottom of one line to the top of the next.
// `spacing` measures from the bottom of a paragraph's last line to the top of
// the next paragraph's first line. They are independent, not cumulative, and
// intentionally use equal values for a consistent vertical rhythm.
#let factor_of_single_line_spacing = 1.0 / 2
#let factor_of_one_and_a_half_line_spacing = 1.5 / 2

// NBR 14724:2024 5.2 requires simple spacing for illustration/table titles.
#let line_leading_of_common_text = font_size_of_common_text * factor_of_single_line_spacing
#let paragraph_spacing_of_common_text = line_leading_of_common_text

// ### Academic-work profile. Perfil de trabalho acadêmico.
#let line_leading_of_larger_text = font_size_of_larger_text * factor_of_one_and_a_half_line_spacing
#let paragraph_spacing_of_larger_text = line_leading_of_larger_text
#let line_leading_of_academic_work_text = font_size_of_common_text * factor_of_one_and_a_half_line_spacing
#let paragraph_spacing_of_academic_work_text = line_leading_of_academic_work_text

// ### Article profile. Perfil de artigo.
#let line_leading_of_article_text = font_size_of_common_text * factor_of_single_line_spacing
#let paragraph_spacing_of_article_text = line_leading_of_article_text

// ### Smaller text. Texto menor.
#let line_leading_of_smaller_text = font_size_of_smaller_text * factor_of_single_line_spacing
#let paragraph_spacing_of_smaller_text = line_leading_of_smaller_text

// ## Block margins. Margens de blocos.
// Project layout conventions unless a component comment cites a specific ABNT spacing rule.
#let block_margin_of_larger_text = font_size_of_larger_text * factor_of_one_and_a_half_line_spacing
#let block_margin_of_common_text = font_size_of_common_text * factor_of_one_and_a_half_line_spacing
#let block_margin_of_smaller_text = font_size_of_smaller_text * factor_of_single_line_spacing
#let block_margin_around_figure = block_margin_of_common_text

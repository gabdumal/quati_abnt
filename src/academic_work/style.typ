// # Academic-work profile style. Estilo do perfil de trabalho acadêmico.

#import "../common/style.typ": line_leading_of_simple_text, paragraph_spacing_of_simple_text

// NBR 14724:2024 §5.2: body text uses 1.5 spacing. Leading and paragraph spacing remain separate.
#let line_leading_of_body_by_default = 1.5 * line_leading_of_simple_text
#let paragraph_spacing_of_body_by_default = 1.5 * paragraph_spacing_of_simple_text

// ## Block margins. Margens de blocos.
// Project convention: factor 1.5 applies one-and-a-half heading-font-size units above and below each heading.
#let scale_of_margin_of_heading_block_by_default = 1.5

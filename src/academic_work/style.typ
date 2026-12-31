// # Academic-work profile style. Estilo do perfil de trabalho acadêmico.

#import "../common/style.typ": line_leading_of_simple_text, paragraph_spacing_of_simple_text

// NBR 14724:2024 §5.2: the body uses 1.5 spacing. Line leading and paragraph spacing remain separate layout properties.
#let line_leading_of_body_by_default = 1.5 * line_leading_of_simple_text
#let paragraph_spacing_of_body_by_default = 1.5 * paragraph_spacing_of_simple_text

// ## Block margins. Margens de blocos.
// These are project layout conventions, independent of line-spacing scales.
#let scale_of_margin_of_heading_block_by_default = 1.5

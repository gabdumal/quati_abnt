// # Article profile style. Estilo do perfil de artigo.

#import "../common/style.typ": line_leading_of_simple_text, paragraph_spacing_of_simple_text

// NBR 6022:2018 §6.1 leaves the article's graphic design to the editor. Quati uses simple spacing for the body text.
#let line_leading_of_body_by_default = line_leading_of_simple_text
#let paragraph_spacing_of_body_by_default = paragraph_spacing_of_simple_text

// ## Block margins. Margens de blocos.
// These are project layout conventions, independent of line-spacing scales.
#let scale_of_margin_of_heading_block_by_default = 1

// # Article profile style. Estilo do perfil de artigo.

#import "../common/style.typ": (
  factor_of_simple_line_leading, factor_of_simple_paragraph_spacing,
)

// Project default: article body text uses 12 pt.
#let base_font_size_by_default = 12pt

// Project convention: larger headings use a relative increase when that treatment is selected.
#let font_scale_of_larger_text = 1.083333

// NBR 6022:2018 §6.1 leaves the article's graphic design to the editor. Quati uses simple spacing for the body text.
#let factor_of_line_leading_of_body_by_default = factor_of_simple_line_leading
#let factor_of_paragraph_spacing_of_body_by_default = factor_of_simple_paragraph_spacing

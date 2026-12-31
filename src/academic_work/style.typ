// # Academic-work profile style. Estilo do perfil de trabalho acadêmico.

#import "../common/style.typ": (
  factor_of_simple_line_leading, factor_of_simple_paragraph_spacing,
)

// NBR 14724:2024 §5.1 recommends 12 pt for the text.
#let base_font_size_by_default = 12pt

// Project convention: larger headings use a relative increase when that treatment is selected.
#let font_scale_of_larger_text = 1.083333

// NBR 14724:2024 §5.2: the body uses 1.5 spacing. Line leading and paragraph spacing remain separate layout properties.
#let factor_of_line_leading_of_body_by_default = 1.5 * factor_of_simple_line_leading
#let factor_of_paragraph_spacing_of_body_by_default = 1.5 * factor_of_simple_paragraph_spacing

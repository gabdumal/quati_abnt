// # Appendix. Apêndice.
// NBR 14724:2024 4.2.3.3

#import "supplementary_material.typ": include_supplementary_material

#let include_appendix(
  element_title: none,
  label: none,
  body,
) = include_supplementary_material(
  heading_supplement: "Apêndice",
  element_title: element_title,
  label: label,
  body: body,
)

// # Appendix. Apêndice.
// NBR 14724:2024 4.2.3.3

#import "supplementary_material.typ": include_supplementary_material_in_document

#let include_appendix_for_document(
  title: none,
  label: none,
  it,
) = include_supplementary_material_in_document(
  heading_of_supplement: "Apêndice",
  title: title,
  label: label,
  body: it,
)

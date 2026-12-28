// # Annex. Anexo.
// NBR 14724:2024 4.2.3.4

#import "supplementary_material.typ": include_supplementary_material

#let include_annex(
  element_title: none,
  label: none,
  body,
) = include_supplementary_material(
  heading_supplement: "Anexo",
  element_title: element_title,
  label: label,
  body: body,
)

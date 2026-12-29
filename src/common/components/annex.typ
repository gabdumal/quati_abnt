// # Annex. Anexo.
// NBR 14724:2024 4.2.3.4

#import "supplementary_material.typ": include_supplementary_material_in_document

#let include_annex_for_document(
  title: none,
  label: none,
  it,
) = include_supplementary_material_in_document(
  heading_of_supplement: "Anexo",
  title: title,
  label: label,
  body: it,
)

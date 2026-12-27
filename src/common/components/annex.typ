// # Annex. Anexo.
// NBR 14724:2024 4.2.3.4

#import "validation.typ": require_content, require_label_or_none

#let include_annex(
  element_title: none,
  label: none,
  body,
) = {
  require_content(element_title, "element_title")
  require_content(body, "body")
  require_label_or_none(label, "label")

  // Annexes must be numbered with letters
  set heading(numbering: "A.1.1")

  [
    // When referenced, annexes must have the supplement "Anexo"
    #heading(supplement: "Anexo", element_title)#label
    #body
  ]
}

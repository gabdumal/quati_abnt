// # Appendix. Apêndice.
// NBR 14724:2024 4.2.3.3

#import "validation.typ": require_content, require_label_or_none

#let include_appendix(
  element_title: none,
  label: none,
  body,
) = {
  require_content(element_title, "element_title")
  require_content(body, "body")
  require_label_or_none(label, "label")

  // Appendixes must be numbered with letters
  set heading(numbering: "A.1.1")

  [
    // When referenced, appendixes must have the supplement "Apêndice"
    #heading(supplement: "Apêndice", element_title)#label
    #body
  ]
}

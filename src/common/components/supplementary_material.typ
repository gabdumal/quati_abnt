// # Supplementary material. Material suplementar.

#import "validation.typ": require_content, require_label_or_none, require_string

#let should_start_supplementary_material_on_new_page = state(
  "quati_abnt_should_start_supplementary_material_on_new_page",
  false,
)
#let should_insert_odd_page_break_before_supplementary_material = state(
  "quati_abnt_should_insert_odd_page_break_before_supplementary_material",
  false,
)

#let include_supplementary_material(
  heading_supplement: none,
  element_title: none,
  label: none,
  body: none,
) = {
  require_string(heading_supplement, "heading_supplement")
  require_content(element_title, "element_title")
  require_content(body, "body")
  require_label_or_none(label, "label")

  set heading(numbering: "A.1.1")

  // PDF bookmarks omit heading supplements, so the bookmark body includes the complete label.
  [#context {
      if should_insert_odd_page_break_before_supplementary_material.get() {
        pagebreak(weak: true, to: "odd")
      }
      if should_start_supplementary_material_on_new_page.get() {
        pagebreak(weak: true)
      }
    }#block(sticky: true)[#heading(
        supplement: heading_supplement,
        bookmarked: false,
      )[#element_title]#label#hide[#context {
        heading(
          level: 1,
          numbering: none,
          outlined: false,
          bookmarked: true,
        )[#upper(
            heading_supplement,
          ) #counter(
            heading,
          ).display("A") #sym.dash.em #element_title]
      }]]#body]
}

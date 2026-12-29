// # Supplementary material. Material suplementar.

#import "heading.typ": register_pdf_bookmark_for_document
#import "validation.typ": require_content, require_label_or_none, require_string

#let state_for_supplement_start_on_new_page = state(
  "quati_abnt_should_start_supplement_on_new_page",
  false,
)
#let state_for_supplement_odd_page_break = state(
  "quati_abnt_should_insert_state_for_supplement_odd_page_break",
  false,
)

#let include_supplementary_material_in_document(
  heading_of_supplement: none,
  title: none,
  label: none,
  body: none,
) = {
  require_string(heading_of_supplement, "heading_of_supplement")
  require_content(title, "title")
  require_content(body, "body")
  require_label_or_none(label, "label")

  set heading(numbering: "A.1.1")

  // PDF bookmarks omit heading supplements, so the bookmark body includes the complete label.
  [#context {
      if state_for_supplement_odd_page_break.get() {
        pagebreak(weak: true, to: "odd")
      }
      if state_for_supplement_start_on_new_page.get() {
        pagebreak(weak: true)
      }
    }#block(
      sticky: true,
    )[#heading(
        supplement: heading_of_supplement,
        bookmarked: false,
        title,
      )#label#register_pdf_bookmark_for_document(
        context [#upper(heading_of_supplement) #sym.space #counter(heading).display("A") #sym.dash.em #title],
      )]#body]
}

// # Headings. Títulos.

#import "../../common/components/heading.typ": format_heading_for_document as format_heading_from_common
#import "page.typ": state_for_odd_page_filtering

#let state_for_page_break_before_heading = state(
  "state_for_page_break_before_heading",
  true,
)

#let allow_content_to_continue_on_page(
  it,
) = {
  state_for_page_break_before_heading.update(false)
  it
  state_for_page_break_before_heading.update(true)
}

#let format_heading_for_academic_work(
  highlight_heading_with_larger_text: false,
  it,
) = context {
  // NBR 14724:2024 5.2.2.

  let heading_is_supplementary_material = it.supplement == [Apêndice] or it.supplement == [Anexo]

  if it.level == 1 and it.outlined and not heading_is_supplementary_material {
    if state_for_page_break_before_heading.get() {
      // If considering odd/even pages, sections should start on odd pages
      if not state_for_odd_page_filtering.get() {
        pagebreak(weak: true, to: "odd")
      }
      pagebreak(weak: true)
    }
  }

  format_heading_from_common(
    highlight_heading_with_larger_text: highlight_heading_with_larger_text,
    it,
  )
}

// # Headings. Títulos.

#import "../../common/components/heading.typ": format_heading as format_heading_from_common
#import "page.typ": state_for_odd_page_filtering

#let format_heading(
  highlight_heading_with_larger_text: false,
  it,
) = context {
  // NBR 14724:2024 §5.2.2: primary sections start on a new page or, in duplex layout, on an odd page. Typst skips a weak break on an empty page, so no separate state exception is needed for pre-textual pages.
  if it.level == 1 and it.outlined {
    if state_for_odd_page_filtering.get() {
      pagebreak(weak: true)
    } else {
      pagebreak(weak: true, to: "odd")
    }
  }

  format_heading_from_common(
    highlight_heading_with_larger_text: highlight_heading_with_larger_text,
    it,
  )
}

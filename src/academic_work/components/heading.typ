// # Headings. Títulos.

#import "../../common/components/heading.typ": format_heading as format_heading_from_common
#import "page.typ": print_on_both_sides_state

#let format_heading(
  highlight_heading_with_larger_text: false,
  it,
) = context {
  // NBR 14724:2024 §5.2.2: primary sections start on a new page when presented only on the anverso, or on an odd page when presented on the anverso and verso. Typst skips a weak break on an empty page.
  if it.level == 1 and it.outlined {
    if print_on_both_sides_state.get() {
      pagebreak(weak: true, to: "odd")
    } else {
      pagebreak(weak: true)
    }
  }

  format_heading_from_common(
    highlight_heading_with_larger_text: highlight_heading_with_larger_text,
    it,
  )
}

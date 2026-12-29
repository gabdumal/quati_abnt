// # Page. Página.

#import "../../common/components/font_family.typ": font_family_of_common_text_state
#import "../../common/style.typ": font_size_of_smaller_text


#let state_for_page_number_display = state("quati_abnt_should_number_this_page", true)
#let state_for_page_counting = state("quati_abnt_should_count_this_page", true)

#let state_for_odd_page_filtering = state("quati_abnt_should_consider_only_odd_pages", true)

#let page_counter_of_document = state("quati_abnt_quantity_of_counted_pages", 0)

#let suppress_page_number_for_page(
  it,
) = {
  state_for_page_number_display.update(false)
  it
  state_for_page_number_display.update(true)
}

#let exclude_page_from_document_page_count(
  it,
) = {
  state_for_page_counting.update(false)
  it
  state_for_page_counting.update(true)
}

#let format_header_for_document(
  page_numbering_enabled: true,
) = context {
  // Keep Typst's physical page counter intact. The custom state below is the
  // logical sequence used by academic-work pagination.
  let physical_page_number = here().page()
  let logical_page_number = page_counter_of_document.get()

  if state_for_page_counting.get() {
    logical_page_number += 1
    page_counter_of_document.update(n => n + 1)
  }

  // NBR 14724:2024 5.3
  // Numbering should be on the right for odd pages and on the left for even pages.
  let page_number_alignment = if state_for_odd_page_filtering.get() {
    end
  } else {
    if calc.rem(physical_page_number, 2) == 1 {
      end
    } else {
      start
    }
  }

  if page_numbering_enabled {
    // Display page number in the header
    if state_for_page_number_display.get() {
      align(page_number_alignment)[
        #text(
          font: font_family_of_common_text_state.get(),
          size: font_size_of_smaller_text,
        )[
          #logical_page_number
        ]
      ]
    }
  }
}

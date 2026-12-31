// # Page numbering. Paginação.

#import "../../common/components/font_family.typ": font_family_of_common_text_state
#import "../../common/style.typ": font_size_of_smaller_text
#import "../../common/components/validation.typ": require_boolean


#let page_number_display_state = state("quati_abnt_page_number_display", true)

#let first_page_number_state = state("quati_abnt_first_page_number", 1)

#let print_on_both_sides_state = state("quati_abnt_print_on_both_sides", false)


#let suppress_page_number_for_page(
  it,
) = {
  page_number_display_state.update(false)
  it
  page_number_display_state.update(true)
}


#let exclude_content_from_page_count(
  it,
) = [
  #it
  #context {
    // NBR 14724:2024 §5.3 excludes the cataloging-data verso from the logical page sequence.
    // Restore the title-page number after the entire content, regardless of how many physical pages it occupies.
    counter(page).update(first_page_number_state.get())
  }
]

#let format_header(
  page_numbering_enabled: true,
) = context {
  let physical_page_number = here().page()

  // NBR 14724:2024 §5.3. The physical page index identifies the printed side; the native page counter supplies the logical number.
  let page_number_alignment = if print_on_both_sides_state.get() {
    if calc.rem(physical_page_number, 2) == 1 {
      end
    } else {
      start
    }
  } else {
    end
  }

  if page_numbering_enabled and page_number_display_state.get() {
    align(page_number_alignment)[
      #text(
        font: font_family_of_common_text_state.get(),
        size: font_size_of_smaller_text,
      )[
        #counter(page).display("1")
      ]
    ]
  }
}


// NBR 14724:2024 §5.3: pre-textual pages are counted but not numbered. Each nonempty list starts on a new page as a project convention; the optional odd-page break follows the duplex-printing setting.
#let include_page_for_pre_textual_list(
  it,
  invisible: false,
) = {
  require_boolean(invisible, "invisible")
  if invisible {
    it
  } else {
    context {
      suppress_page_number_for_page([
        #page()[#it]
        #if print_on_both_sides_state.get() {
          pagebreak(weak: true, to: "odd")
        }
      ])
    }
  }
}

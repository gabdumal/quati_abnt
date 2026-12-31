// # Page numbering. Paginação.

#import "../../common/style.typ": font_size_of_smaller_text
#import "../../common/components/validation.typ": (
  require_boolean, require_content, require_font_family, require_positive_integer,
)


#let page_number_display_state = state("quati_abnt_page_number_display", true)


#let suppress_page_number_for_page(body) = {
  require_content(body, "body")
  page_number_display_state.update(false)
  body
  page_number_display_state.update(true)
}


#let exclude_content_from_page_count(
  body,
  first_page_number: 1,
) = {
  require_content(body, "body")
  require_positive_integer(first_page_number, "first_page_number")

  [
    #body
    #context {
      // NBR 14724:2024 §5.3 excludes the cataloging-data verso from the logical page sequence.
      // Restore the title-page number after the entire content, regardless of how many physical pages it occupies.
      counter(page).update(first_page_number)
    }
  ]
}


#let format_header(
  font_family_of_common_text: none,
  page_numbering_enabled: true,
  print_on_both_sides: false,
) = context {
  require_font_family(font_family_of_common_text, "font_family_of_common_text")
  require_boolean(page_numbering_enabled, "page_numbering_enabled")
  require_boolean(print_on_both_sides, "print_on_both_sides")
  let physical_page_number = here().page()

  // NBR 14724:2024 §5.3. The physical page index identifies the printed side; the native page counter supplies the logical number.
  let page_number_alignment = if print_on_both_sides {
    if calc.rem(physical_page_number, 2) == 1 { end } else { start }
  } else {
    end
  }

  if page_numbering_enabled and page_number_display_state.get() {
    align(page_number_alignment)[
      #text(
        font: font_family_of_common_text,
        size: font_size_of_smaller_text,
      )[
        #counter(page).display("1")
      ]
    ]
  }
}


// NBR 14724:2024 §5.3: pre-textual pages are counted but not numbered. Each nonempty list starts on a new page as a project convention; the optional odd-page break follows the profile configuration.
#let include_page_for_pre_textual_list(
  body,
  invisible: false,
  print_on_both_sides: false,
) = {
  require_content(body, "body")
  require_boolean(invisible, "invisible")
  require_boolean(print_on_both_sides, "print_on_both_sides")
  if invisible {
    body
  } else {
    context {
      suppress_page_number_for_page([
        #page()[#body]
        #if print_on_both_sides {
          pagebreak(weak: true, to: "odd")
        }
      ])
    }
  }
}

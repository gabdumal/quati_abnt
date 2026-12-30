// # Glossary. Glossário.
// NBR 14724:2024 §4.2.3.2.

#import "../../../common/components/glossary.typ": include_glossary
#import "../../components/page.typ": print_on_both_sides_state
#import "../../../common/components/validation.typ": require_array, require_boolean, require_content, require_function

#let include_page_for_glossary(
  disable_back_references: true,
  invisible: false,
  printer_for_entries: none,
  title: "Glossário",
  outline: true,
  entries: none,
) = context {
  require_array(entries, "entries", allow_empty: false)
  require_boolean(disable_back_references, "disable_back_references")
  require_boolean(invisible, "invisible")
  require_boolean(outline, "outline")
  require_content(title, "title")
  if printer_for_entries != none { require_function(printer_for_entries, "printer_for_entries") }

  let options_for_glossary_page = (
    disable_back_references: disable_back_references,
    invisible: invisible,
    printer_for_entries: printer_for_entries,
    title: title,
    outline: outline,
  )

  // If the glossary is not printed, no page is created for it.
  if (invisible == true) {
    include_glossary(
      ..options_for_glossary_page,
      entries: entries,
    )
  } else {
    let glossary_page_content = include_glossary(
      ..options_for_glossary_page,
      entries: entries,
    )

    // Outlined level-one headings already start a page; only unoutlined lists need an explicit page container.
    if outline {
      glossary_page_content
    } else {
      page()[#glossary_page_content]
    }

    if print_on_both_sides_state.get() {
      pagebreak(weak: true, to: "odd")
    }
  }
}

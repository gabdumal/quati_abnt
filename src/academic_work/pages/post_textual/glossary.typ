// # Glossary. Glossário.
// NBR 14724:2024 §4.2.3.2.

#import "../../../common/components/glossary.typ": include_glossary
#import "../../../common/components/validation.typ": require_array, require_boolean, require_content

#let include_page_for_glossary(
  entries,
  disable_back_references: true,
  invisible: false,
  title: "Glossário",
  outline: true,
  print_on_both_sides: false,
) = context {
  require_array(entries, "entries", allow_empty: false)
  require_boolean(disable_back_references, "disable_back_references")
  require_boolean(invisible, "invisible")
  require_boolean(outline, "outline")
  require_content(title, "title")
  require_boolean(print_on_both_sides, "print_on_both_sides")

  let options_for_glossary_page = (
    disable_back_references: disable_back_references,
    invisible: invisible,
    title: title,
    outline: outline,
  )

  // If the glossary is not printed, no page is created for it.
  if (invisible == true) {
    include_glossary(
      entries,
      ..options_for_glossary_page,
    )
  } else {
    let glossary_page_content = include_glossary(
      entries,
      ..options_for_glossary_page,
    )

    // Outlined level-one headings already start a page; only unoutlined lists need an explicit page container.
    if outline {
      glossary_page_content
    } else {
      page()[#glossary_page_content]
    }

    if print_on_both_sides {
      pagebreak(weak: true, to: "odd")
    }
  }
}

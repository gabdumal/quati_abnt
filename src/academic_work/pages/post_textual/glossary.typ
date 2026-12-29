// # Glossary. Glossário.
// NBR 14724:2024 4.2.3.2

#import "../../../common/components/glossary.typ": include_glossary_for_document
#import "../../components/heading.typ": allow_content_to_continue_on_page
#import "../../components/page.typ": state_for_odd_page_filtering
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

  // If the glossary must not be printed, no page will be crated for it
  if (invisible == true) {
    include_glossary_for_document(
      ..options_for_glossary_page,
      entries: entries,
    )
  } else {
    allow_content_to_continue_on_page()[
      #page()[
        #include_glossary_for_document(
          ..options_for_glossary_page,
          entries: entries,
        )
      ]

      #if not state_for_odd_page_filtering.get() {
        pagebreak(weak: true, to: "odd")
      }
    ]
  }
}

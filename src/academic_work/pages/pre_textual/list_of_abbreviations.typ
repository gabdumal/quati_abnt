// # List of abbreviations. Lista de abreviaturas e siglas.
// NBR 14724:2024 4.2.1.11

#import "../../components/entry_on_simple_glossary_lists.typ": format_entry_of_glossary_for_document
#import "../../components/page.typ": suppress_page_number_for_page
#import "../post_textual/glossary.typ": include_page_for_glossary
#import "../../../common/components/validation.typ": (
  require_array, require_boolean, require_content, require_dictionary_fields,
)

#let include_page_for_list_of_abbreviations(
  invisible: false,
  entries: none,
) = {
  require_boolean(invisible, "invisible")
  require_array(entries, "entries", allow_empty: false)
  for abbreviation_index in range(entries.len()) {
    let abbreviation_entry = entries.at(abbreviation_index)
    require_dictionary_fields(abbreviation_entry, "entries[" + str(abbreviation_index) + "]", ("key", "short", "long"))
    require_content(abbreviation_entry.key, "entries[" + str(abbreviation_index) + "].key")
    require_content(abbreviation_entry.short, "entries[" + str(abbreviation_index) + "].short")
    require_content(abbreviation_entry.long, "entries[" + str(abbreviation_index) + "].long")
  }

  suppress_page_number_for_page(
    include_page_for_glossary(
      disable_back_references: true,
      invisible: invisible,
      printer_for_entries: format_entry_of_glossary_for_document,
      title: "Lista de abreviaturas e siglas",
      outline: false,
      entries: entries,
    ),
  )
}

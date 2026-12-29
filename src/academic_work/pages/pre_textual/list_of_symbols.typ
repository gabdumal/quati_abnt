// # List of symbols. Lista de símbolos.
// NBR 14724:2024 4.2.1.12

#import "../../components/entry_on_simple_glossary_lists.typ": format_entry_of_glossary_for_document
#import "../../components/page.typ": suppress_page_number_for_page
#import "../post_textual/glossary.typ": include_page_for_glossary
#import "../../../common/components/validation.typ": (
  require_array, require_boolean, require_content, require_dictionary_fields,
)

#let include_page_for_list_of_symbols(
  invisible: false,
  entries: none,
) = {
  require_boolean(invisible, "invisible")
  require_array(entries, "entries", allow_empty: false)
  for symbol_index in range(entries.len()) {
    let symbol_entry = entries.at(symbol_index)
    require_dictionary_fields(symbol_entry, "entries[" + str(symbol_index) + "]", ("key", "short", "long"))
    require_content(symbol_entry.key, "entries[" + str(symbol_index) + "].key")
    require_content(symbol_entry.short, "entries[" + str(symbol_index) + "].short")
    require_content(symbol_entry.long, "entries[" + str(symbol_index) + "].long")
  }

  suppress_page_number_for_page(
    include_page_for_glossary(
      disable_back_references: true,
      invisible: invisible,
      printer_for_entries: format_entry_of_glossary_for_document,
      title: "Lista de símbolos",
      outline: false,
      entries: entries,
    ),
  )
}

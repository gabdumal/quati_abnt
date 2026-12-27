// # List of symbols. Lista de símbolos.
// NBR 14724:2024 4.2.1.12

#import "../../components/entry_on_simple_glossary_lists.typ": print_gloss
#import "../../components/page.typ": not_number_page
#import "../post_textual/glossary.typ": include_glossary_page
#import "../../../common/components/validation.typ": (
  require_array, require_boolean, require_content, require_dictionary_fields,
)

#let include_list_of_symbols_page(
  invisible: false,
  symbols_entries: none,
) = {
  require_boolean(invisible, "invisible")
  require_array(symbols_entries, "symbols_entries", allow_empty: false)
  for index in range(symbols_entries.len()) {
    let entry = symbols_entries.at(index)
    require_dictionary_fields(entry, "symbols_entries[" + str(index) + "]", ("key", "short", "long"))
    require_content(entry.key, "symbols_entries[" + str(index) + "].key")
    require_content(entry.short, "symbols_entries[" + str(index) + "].short")
    require_content(entry.long, "symbols_entries[" + str(index) + "].long")
  }

  not_number_page(
    include_glossary_page(
      disable_back_references: true,
      invisible: invisible,
      print_gloss: print_gloss,
      element_title: "Lista de símbolos",
      outlined: false,
      entries: symbols_entries,
    ),
  )
}

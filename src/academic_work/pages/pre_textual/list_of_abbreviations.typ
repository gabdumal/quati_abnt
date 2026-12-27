// # List of abbreviations. Lista de abreviaturas e siglas.
// NBR 14724:2024 4.2.1.11

#import "../../components/entry_on_simple_glossary_lists.typ": print_gloss
#import "../../components/page.typ": not_number_page
#import "../post_textual/glossary.typ": include_glossary_page
#import "../../../common/components/validation.typ": (
  require_array, require_boolean, require_content, require_dictionary_fields,
)

#let include_list_of_abbreviations_page(
  invisible: false,
  abbreviations_entries: none,
) = {
  require_boolean(invisible, "invisible")
  require_array(abbreviations_entries, "abbreviations_entries", allow_empty: false)
  for index in range(abbreviations_entries.len()) {
    let entry = abbreviations_entries.at(index)
    require_dictionary_fields(entry, "abbreviations_entries[" + str(index) + "]", ("key", "short", "long"))
    require_content(entry.key, "abbreviations_entries[" + str(index) + "].key")
    require_content(entry.short, "abbreviations_entries[" + str(index) + "].short")
    require_content(entry.long, "abbreviations_entries[" + str(index) + "].long")
  }

  not_number_page(
    include_glossary_page(
      disable_back_references: true,
      invisible: invisible,
      print_gloss: print_gloss,
      element_title: "Lista de abreviaturas e siglas",
      outlined: false,
      entries: abbreviations_entries,
    ),
  )
}

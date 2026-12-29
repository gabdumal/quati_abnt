// # Terms. Termos.

#import "../packages.typ": quati-abnt.common.components.format_text_for_foreign_language, quati-abnt.common.components.term_from_list


// ## Definition. Definição.
#let term_entries = (
  (
    key: "link",
    short: format_text_for_foreign_language[link],
    short_capitalized: format_text_for_foreign_language[Link],
    plural: format_text_for_foreign_language[links],
    plural_capitalized: format_text_for_foreign_language[Links],
  ),
  (
    key: "script",
    short: format_text_for_foreign_language[script],
    plural: format_text_for_foreign_language[scripts],
  ),
  (
    key: "software",
    short: format_text_for_foreign_language[software],
  ),
  (
    key: "web",
    short: format_text_for_foreign_language[web],
  ),
)


// ## Access. Acesso.
#let term_for_key = (
  capitalize: false,
  field: "short",
  plural: false,
  key,
) => {
  term_from_list(
    capitalize: capitalize,
    field: field,
    plural: plural,
    entries: term_entries,
    key: key,
  )
}

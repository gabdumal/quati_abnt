// # Terms. Termos.

#import "../profile.typ": template

#let (foreign_language, term_from_list) = template.components


// ## Definition. Definição.

#let term_entries = (
  (
    key: "link",
    short: foreign_language[link],
    short_capitalized: foreign_language[Link],
    plural: foreign_language[links],
    plural_capitalized: foreign_language[Links],
  ),
  (
    key: "script",
    short: foreign_language[script],
    plural: foreign_language[scripts],
  ),
  (
    key: "software",
    short: foreign_language[software],
  ),
  (
    key: "web",
    short: foreign_language[web],
  ),
)


// ## Access. Acesso.

#let term = (
  key,
  capitalize: false,
  field: "short",
  plural: false,
) => {
  term_from_list(
    key,
    entries: term_entries,
    capitalize: capitalize,
    field: field,
    plural: plural,
  )
}

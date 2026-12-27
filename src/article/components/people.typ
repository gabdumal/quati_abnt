// # People. Pessoas.

#import "../../common/components/font_family.typ": font_family_for_common_text_state
#import "../../common/components/validation.typ": (
  require_array, require_content, require_dictionary_fields, require_optional_one_of,
)

#let print_person(
  person: none,
) = context {
  require_dictionary_fields(
    person,
    "person",
    ("first_name", "last_name", "curriculum"),
    allowed_fields: ("first_name", "middle_name", "last_name", "curriculum", "gender"),
  )
  require_content(person.first_name, "person.first_name")
  require_content(person.last_name, "person.last_name")
  require_content(person.curriculum, "person.curriculum")

  let middle_name = person.at("middle_name", default: none)
  if middle_name != none { require_content(middle_name, "person.middle_name") }
  if "gender" in person { require_optional_one_of(person.gender, "person.gender", ("m", "f")) }

  [#person.first_name#if middle_name != none [ #middle_name] #person.last_name]
  text(
    font: font_family_for_common_text_state.get(),
    footnote(
      numbering: "*",
      person.curriculum,
    ),
  )
}

#let print_people(
  people: none,
  joiner: ", ",
) = {
  require_array(people, "people", allow_empty: false)
  require_content(joiner, "joiner")

  let rendered_people = people.map(person => print_person(person: person))
  rendered_people.join(joiner)
}

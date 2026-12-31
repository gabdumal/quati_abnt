// # People. Pessoas.

#import "../../common/components/validation.typ": (
  require_array, require_content, require_dictionary_fields, require_font_family, require_optional_one_of,
)

#let print_person(
  person,
  font_family_of_common_text: none,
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
  require_font_family(font_family_of_common_text, "font_family_of_common_text")

  let middle_name_of_person = person.at("middle_name", default: none)
  if middle_name_of_person != none { require_content(middle_name_of_person, "person.middle_name") }
  if "gender" in person { require_optional_one_of(person.gender, "person.gender", ("m", "f")) }

  [#person.first_name#if middle_name_of_person != none [ #middle_name_of_person] #person.last_name]
  text(
    font: font_family_of_common_text,
    footnote(numbering: "*", person.curriculum),
  )
}

#let print_people(
  people,
  separator: ", ",
  font_family_of_common_text: none,
) = {
  require_array(people, "people", allow_empty: false)
  require_content(separator, "separator")
  require_font_family(font_family_of_common_text, "font_family_of_common_text")

  people.map(
    person_record => print_person(
      person_record,
      font_family_of_common_text: font_family_of_common_text,
    ),
  ).join(separator)
}

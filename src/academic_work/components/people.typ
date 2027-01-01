// # People. Pessoas.

#import "../../common/components/validation.typ": (
  require_array, require_boolean, require_content, require_dictionary_fields, require_optional_content,
  require_optional_one_of,
  require_string,
)

#let name_fields_of_person(
  person,
  validation_path: "person",
) = {
  require_string(validation_path, "validation_path")
  require_dictionary_fields(
    person,
    validation_path,
    ("first_name", "last_name"),
    allowed_fields: ("first_name", "middle_name", "last_name", "gender", "prefix", "organization", "is_co_advisor"),
  )
  require_content(person.first_name, validation_path + ".first_name")
  require_content(person.last_name, validation_path + ".last_name")
  if "middle_name" in person {
    require_optional_content(person.middle_name, validation_path + ".middle_name")
  }
  if "gender" in person {
    require_optional_one_of(person.gender, validation_path + ".gender", ("m", "f"))
  }
  if "is_co_advisor" in person {
    require_boolean(person.is_co_advisor, validation_path + ".is_co_advisor")
  }

  if "gender" in person {
    (
      first_name: person.first_name,
      middle_name: person.at("middle_name", default: none),
      last_name: person.last_name,
      gender: person.gender,
    )
  } else {
    (
      first_name: person.first_name,
      middle_name: person.at("middle_name", default: none),
      last_name: person.last_name,
    )
  }
}

#let print_person(
  person,
  surname_first: false,
) = {
  require_dictionary_fields(
    person,
    "person",
    ("first_name", "last_name"),
    allowed_fields: ("first_name", "middle_name", "last_name", "gender"),
  )
  require_content(person.first_name, "person.first_name")
  require_content(person.last_name, "person.last_name")
  require_boolean(surname_first, "surname_first")
  let middle_name_of_person = person.at("middle_name", default: none)
  if middle_name_of_person != none { require_content(middle_name_of_person, "person.middle_name") }
  if "gender" in person { require_optional_one_of(person.gender, "person.gender", ("m", "f")) }

  if surname_first {
    [#person.last_name, #person.first_name#if middle_name_of_person != none [ #middle_name_of_person]]
  } else {
    [#person.first_name#if middle_name_of_person != none [ #middle_name_of_person] #person.last_name]
  }
}

#let print_people(
  people,
  separator: ", ",
) = {
  require_array(people, "people", allow_empty: false)
  require_content(separator, "separator")

  let people_formatted_for_output = people.map(
    person_record => print_person(person_record, surname_first: false),
  )
  people_formatted_for_output.join(separator)
}

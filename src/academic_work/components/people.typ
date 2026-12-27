// # People. Pessoas.

#import "../../common/components/validation.typ": (
  require_array, require_boolean, require_content, require_dictionary_fields, require_optional_content,
  require_optional_one_of,
)

// Select the identity fields consumed by `print_person` from a richer record
// (for example, an advisor or examiner with prefix/organization metadata).
// The owning component remains responsible for validating its additional fields.
#let get_person_name_fields(
  person: none,
  argument_name: "person",
) = {
  require_dictionary_fields(
    person,
    argument_name,
    ("first_name", "last_name"),
    allowed_fields: ("first_name", "middle_name", "last_name", "gender", "prefix", "organization"),
  )
  require_content(person.first_name, argument_name + ".first_name")
  require_content(person.last_name, argument_name + ".last_name")
  if "middle_name" in person {
    require_optional_content(person.middle_name, argument_name + ".middle_name")
  }
  if "gender" in person {
    require_optional_one_of(person.gender, argument_name + ".gender", ("m", "f"))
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
  person: none,
  last_name_first: false,
) = {
  require_dictionary_fields(
    person,
    "person",
    ("first_name", "last_name"),
    allowed_fields: ("first_name", "middle_name", "last_name", "gender"),
  )
  require_content(person.first_name, "person.first_name")
  require_content(person.last_name, "person.last_name")
  require_boolean(last_name_first, "last_name_first")
  let middle_name = person.at("middle_name", default: none)
  if middle_name != none { require_content(middle_name, "person.middle_name") }
  if "gender" in person { require_optional_one_of(person.gender, "person.gender", ("m", "f")) }

  if last_name_first {
    [#person.last_name, #person.first_name#if middle_name != none [ #middle_name]]
  } else {
    [#person.first_name#if middle_name != none [ #middle_name] #person.last_name]
  }
}

#let print_people(
  people: none,
  joiner: ", ",
) = {
  require_array(people, "people", allow_empty: false)
  require_content(joiner, "joiner")

  let rendered_people = people.map(person => print_person(person: person, last_name_first: false))
  rendered_people.join(joiner)
}

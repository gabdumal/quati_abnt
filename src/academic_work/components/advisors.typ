// # Advisors. Orientadores.

#import "../../common/components/text.typ": capitalize_first_letter
#import "../../common/components/validation.typ": (
  require_array, require_boolean, require_content, require_dictionary_fields, require_one_of, require_optional_one_of,
  require_string,
)
#import "../components/people.typ": name_fields_of_person, print_person

#let role_of_advisor(
  gender: none,
  is_co_advisor: false,
) = {
  require_one_of(gender, "gender", ("m", "f"))
  require_boolean(is_co_advisor, "is_co_advisor")

  if is_co_advisor { "co" }
  "orientador"
  if gender == "f" { "a" }
}

#let validate_advisor(advisor_record, validation_path: "advisor") = {
  require_string(validation_path, "validation_path")
  require_dictionary_fields(
    advisor_record,
    validation_path,
    ("gender", "is_co_advisor", "prefix", "first_name", "last_name"),
    allowed_fields: ("gender", "is_co_advisor", "prefix", "first_name", "middle_name", "last_name", "organization"),
  )
  require_one_of(advisor_record.gender, validation_path + ".gender", ("m", "f"))
  require_boolean(advisor_record.is_co_advisor, validation_path + ".is_co_advisor")
  require_content(advisor_record.prefix, validation_path + ".prefix")
  if "organization" in advisor_record and advisor_record.organization != none {
    require_dictionary_fields(
      advisor_record.organization,
      validation_path + ".organization",
      ("name",),
      allowed_fields: ("name", "gender"),
    )
    require_content(advisor_record.organization.name, validation_path + ".organization.name")
    if "gender" in advisor_record.organization {
      require_optional_one_of(advisor_record.organization.gender, validation_path + ".organization.gender", ("m", "f"))
    }
  }
  none
}

#let print_advisors = advisors => {
  require_array(advisors, "advisors", allow_empty: false)

  for advisor_index in range(advisors.len()) {
    let advisor_record = advisors.at(advisor_index)
    let validation_path = "advisors[" + str(advisor_index) + "]"
    validate_advisor(advisor_record, validation_path: validation_path)

    [
      #capitalize_first_letter(
        role_of_advisor(
          gender: advisor_record.gender,
          is_co_advisor: advisor_record.is_co_advisor,
        ),
      ):
      #advisor_record.prefix
      #print_person(
        name_fields_of_person(
          advisor_record,
          validation_path: validation_path,
        ),
      )
      #linebreak()
    ]
  }
}

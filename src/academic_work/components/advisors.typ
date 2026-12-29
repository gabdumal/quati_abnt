// # Advisors. Orientadores.

#import "../../common/components/text.typ": capitalize_first_letter_of_content
#import "../../common/components/validation.typ": (
  require_array, require_boolean, require_content, require_dictionary_fields, require_one_of, require_optional_content,
  require_optional_one_of,
)
#import "../components/people.typ": name_fields_of_person, print_person_for_academic_work

#let role_of_advisor(
  gender: none,
  co_advisor: false,
) = {
  require_one_of(gender, "gender", ("m", "f"))
  require_boolean(co_advisor, "co_advisor")

  if co_advisor { "co" }
  "orientador"
  if gender == "f" { "a" }
}

#let validate_advisor_for_document(advisor_record, validation_path: "advisor") = {
  require_dictionary_fields(
    advisor_record,
    validation_path,
    ("gender", "prefix", "first_name", "last_name"),
    allowed_fields: ("gender", "prefix", "first_name", "middle_name", "last_name", "organization"),
  )
  require_one_of(advisor_record.gender, validation_path + ".gender", ("m", "f"))
  require_content(advisor_record.prefix, validation_path + ".prefix")
  require_content(advisor_record.first_name, validation_path + ".first_name")
  require_content(advisor_record.last_name, validation_path + ".last_name")
  if "middle_name" in advisor_record {
    require_optional_content(advisor_record.middle_name, validation_path + ".middle_name")
  }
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

#let print_advisors_for_academic_work = (
  advisors: none,
) => {
  require_array(advisors, "advisors", allow_empty: false)

  let advisor_is_first_in_list = true
  for advisor_index in range(advisors.len()) {
    let advisor_record = advisors.at(advisor_index)
    let validation_path = "advisors[" + str(advisor_index) + "]"
    validate_advisor_for_document(advisor_record, validation_path: validation_path)

    [
      #capitalize_first_letter_of_content(
        role_of_advisor(
          gender: advisor_record.gender,
          co_advisor: not advisor_is_first_in_list,
        ),
      ):
      #advisor_record.prefix
      #print_person_for_academic_work(
        person: name_fields_of_person(
          person: advisor_record,
          validation_path: validation_path,
        ),
      )
      #linebreak()
    ]
    advisor_is_first_in_list = false
  }
}

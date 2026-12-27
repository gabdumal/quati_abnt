// # Advisors. Orientadores.

#import "../../common/components/text.typ": capitalize_first_letter
#import "../../common/components/validation.typ": (
  require_array, require_boolean, require_content, require_dictionary_fields, require_one_of, require_optional_content,
  require_optional_one_of,
)
#import "../components/people.typ": get_person_name_fields, print_person

#let get_advisor_role(
  gender: none,
  is_co_advisor: false,
) = {
  require_one_of(gender, "gender", ("m", "f"))
  require_boolean(is_co_advisor, "is_co_advisor")

  if is_co_advisor { "co" }
  "orientador"
  if gender == "f" { "a" }
}

#let validate_advisor(advisor, argument_name: "advisor") = {
  require_dictionary_fields(
    advisor,
    argument_name,
    ("gender", "prefix", "first_name", "last_name"),
    allowed_fields: ("gender", "prefix", "first_name", "middle_name", "last_name", "organization"),
  )
  require_one_of(advisor.gender, argument_name + ".gender", ("m", "f"))
  require_content(advisor.prefix, argument_name + ".prefix")
  require_content(advisor.first_name, argument_name + ".first_name")
  require_content(advisor.last_name, argument_name + ".last_name")
  if "middle_name" in advisor {
    require_optional_content(advisor.middle_name, argument_name + ".middle_name")
  }
  if "organization" in advisor and advisor.organization != none {
    require_dictionary_fields(
      advisor.organization,
      argument_name + ".organization",
      ("name",),
      allowed_fields: ("name", "gender"),
    )
    require_content(advisor.organization.name, argument_name + ".organization.name")
    if "gender" in advisor.organization {
      require_optional_one_of(advisor.organization.gender, argument_name + ".organization.gender", ("m", "f"))
    }
  }
  none
}

#let print_advisors = (
  advisors: none,
) => {
  require_array(advisors, "advisors", allow_empty: false)

  let is_first_advisor = true
  for index in range(advisors.len()) {
    let advisor = advisors.at(index)
    let argument_name = "advisors[" + str(index) + "]"
    validate_advisor(advisor, argument_name: argument_name)

    [
      #capitalize_first_letter(
        get_advisor_role(
          gender: advisor.gender,
          is_co_advisor: not is_first_advisor,
        ),
      ):
      #advisor.prefix
      #print_person(
        person: get_person_name_fields(
          person: advisor,
          argument_name: argument_name,
        ),
      )
      #linebreak()
    ]
    is_first_advisor = false
  }
}

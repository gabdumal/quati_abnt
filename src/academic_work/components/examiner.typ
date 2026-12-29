// # Examiner Signature. Assinatura do examinador.
// NBR 14724:2024 4.2.1.3

#import "../../common/components/text.typ": capitalize_first_letter_of_content
#import "../../common/components/validation.typ": require_content, require_dictionary_fields, require_optional_one_of
#import "../../common/style.typ": line_leading_of_academic_work_text
#import "../components/people.typ": name_fields_of_person, print_person_for_academic_work

#let print_examiner_for_academic_work(
  examiner: none,
  role: none,
) = {
  require_dictionary_fields(
    examiner,
    "examiner",
    ("first_name", "last_name", "prefix", "organization"),
    allowed_fields: ("first_name", "middle_name", "last_name", "prefix", "organization", "gender"),
  )
  require_content(examiner.first_name, "examiner.first_name")
  require_content(examiner.last_name, "examiner.last_name")
  require_content(examiner.prefix, "examiner.prefix")
  require_dictionary_fields(
    examiner.organization,
    "examiner.organization",
    ("name",),
    allowed_fields: ("name", "gender"),
  )
  require_content(examiner.organization.name, "examiner.organization.name")
  if "gender" in examiner.organization {
    require_optional_one_of(examiner.organization.gender, "examiner.organization.gender", ("m", "f"))
  }
  if role != none { require_content(role, "role") }

  block(
    above: 1.5cm,
  )[
    #block(below: line_leading_of_academic_work_text)[#line(length: 100%)]
    #par()[
      #examiner.prefix
      #print_person_for_academic_work(
        person: name_fields_of_person(
          person: examiner,
          validation_path: "examiner",
        ),
      )
      #if role != none [#sym.dash.en #capitalize_first_letter_of_content(role)]
      #linebreak()
      #examiner.organization.name
    ]
  ]
}

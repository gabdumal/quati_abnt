// # Examiner Signature. Assinatura do examinador.
// NBR 14724:2024 §4.2.1.3.

#import "../../common/components/text.typ": capitalize_first_letter
#import "../../common/components/validation.typ": require_content, require_dictionary_fields, require_optional_one_of
#import "../components/people.typ": name_fields_of_person, print_person
#import "../style.typ": line_leading_of_simple_text, paragraph_spacing_of_simple_text

#let print_examiner(
  examiner,
  role: none,
) = {
  require_dictionary_fields(
    examiner,
    "examiner",
    ("first_name", "last_name", "prefix", "organization"),
    allowed_fields: ("first_name", "middle_name", "last_name", "prefix", "organization", "gender", "is_co_advisor"),
  )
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
    above: 1.25cm,
  )[
    #block(below: auto)[#line(length: 100%)]
    #par(
      leading: line_leading_of_simple_text,
      spacing: paragraph_spacing_of_simple_text,
    )[
      #examiner.prefix
      #print_person(
        name_fields_of_person(
          examiner,
          validation_path: "examiner",
        ),
      )
      #if role != none [#sym.dash.en #capitalize_first_letter(role)]
      #linebreak()
      #examiner.organization.name
    ]
  ]
}

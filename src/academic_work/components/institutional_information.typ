// # Institutional information. Informações institucionais.
// NBR 14724:2024 §4.2.1.3.

#import "../../common/components/validation.typ": (
  require_content, require_dictionary_fields, require_function, require_optional_one_of,
)

#let print_institutional_information(
  organization: none,
  institution: none,
  department: none,
  program: none,
  separator: linebreak(),
) = {
  require_dictionary_fields(organization, "organization", ("name",), allowed_fields: ("name", "gender"))
  require_content(organization.name, "organization.name")
  for (information_name, information_record) in (
    ("institution", institution),
    ("department", department),
    ("program", program),
  ) {
    if information_record != none {
      require_dictionary_fields(information_record, information_name, ("name",), allowed_fields: ("name", "gender"))
      require_content(information_record.name, information_name + ".name")
      if "gender" in information_record {
        require_optional_one_of(information_record.gender, information_name + ".gender", ("m", "f"))
      }
    }
  }
  let separator_for_output = if type(separator) == function {
    require_function(separator, "separator")
    separator()
  } else {
    require_content(separator, "separator")
    separator
  }
  require_content(separator_for_output, "separator")

  [
    // CDC UFJF 2023 recommends uppercase, although it is optional.
    #organization.name
    #if institution != none [#separator_for_output #institution.name]
    #if department != none [#separator_for_output #department.name]
    #if program != none [#separator_for_output #program.name]
  ]
}

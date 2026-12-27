// # Institutional information. Informações institucionais.
// NBR 14724:2024 4.2.1.3

#import "../../common/components/validation.typ": require_content, require_dictionary_fields, require_optional_one_of

#let print_institutional_information(
  organization: none,
  institution: none,
  department: none,
  program: none,
  joiner: linebreak(),
) = {
  require_dictionary_fields(organization, "organization", ("name",), allowed_fields: ("name", "gender"))
  require_content(organization.name, "organization.name")
  for (name, value) in (("institution", institution), ("department", department), ("program", program)) {
    if value != none {
      require_dictionary_fields(value, name, ("name",), allowed_fields: ("name", "gender"))
      require_content(value.name, name + ".name")
      if "gender" in value { require_optional_one_of(value.gender, name + ".gender", ("m", "f")) }
    }
  }
  let separator = if type(joiner) == function { joiner() } else { joiner }
  require_content(separator, "joiner")

  [
    // CDC UFJF 2023 recommends uppercase, although it is optional.
    #organization.name
    #if institution != none [#separator #institution.name]
    #if department != none [#separator #department.name]
    #if program != none [#separator #program.name]
  ]
}

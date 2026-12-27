// # Nature of the work. Natureza do trabalho.
// NBR 14724:2024 4.2.1.1.1, NBR 14724:2024 4.2.1.3

#import "../../common/components/gender.typ": get_gender_ending
#import "../../common/components/text.typ": capitalize_first_letter
#import "../../common/components/validation.typ": require_array, require_content, require_dictionary_fields, require_one_of, require_optional_content

#let print_nature(
  authors: none,
  organization: none,
  program: none,
  type_of_work: none,
  degree: none,
  degree_topic: none,
  area_of_concentration: none,
) = {
  require_array(authors, "authors", allow_empty: false)
  for index in range(authors.len()) {
    let author = authors.at(index)
    require_dictionary_fields(author, "authors[" + str(index) + "]", ("gender",), allowed_fields: ("first_name", "middle_name", "last_name", "gender"))
    require_one_of(author.gender, "authors[" + str(index) + "].gender", ("m", "f"))
    for field in ("first_name", "middle_name", "last_name") {
      if field in author { require_optional_content(author.at(field), "authors[" + str(index) + "]." + field) }
    }
  }
  require_dictionary_fields(organization, "organization", ("name", "gender"), allowed_fields: ("name", "gender"))
  require_dictionary_fields(program, "program", ("name", "gender"), allowed_fields: ("name", "gender"))
  require_dictionary_fields(type_of_work, "type_of_work", ("name", "gender"), allowed_fields: ("name", "gender"))
  require_dictionary_fields(degree, "degree", ("title",), allowed_fields: ("name", "title"))
  require_dictionary_fields(degree.title, "degree.title", ("masculine", "feminine"), allowed_fields: ("masculine", "feminine"))

  require_content(organization.name, "organization.name")
  require_content(program.name, "program.name")
  require_content(type_of_work.name, "type_of_work.name")
  require_content(degree_topic, "degree_topic")
  require_content(degree.title.masculine, "degree.title.masculine")
  require_content(degree.title.feminine, "degree.title.feminine")
  require_one_of(organization.gender, "organization.gender", ("m", "f"))
  require_one_of(program.gender, "program.gender", ("m", "f"))
  require_one_of(type_of_work.gender, "type_of_work.gender", ("m", "f"))
  if area_of_concentration != none { require_content(area_of_concentration, "area_of_concentration") }

  let gender_ending_of_type_of_work = get_gender_ending(gender: type_of_work.gender)
  let preposition_of_program = if program.gender == "m" { "ao" } else { "à" }

  let degree_title = degree.title.feminine
  for author in authors {
    if author.gender == "m" {
      degree_title = degree.title.masculine
      break
    }
  }

  [
    #capitalize_first_letter(type_of_work.name)
    apresentad#gender_ending_of_type_of_work
    #preposition_of_program
    #program.name
    d#get_gender_ending(gender: organization.gender)
    #organization.name
    como requisito parcial
    à obtenção do título de
    #capitalize_first_letter(degree_title) em
    #degree_topic.
    #if area_of_concentration != none [
      Área de concentração: #area_of_concentration.
    ]
  ]
}

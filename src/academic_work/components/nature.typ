// # Nature of the work. Natureza do trabalho.
// NBR 14724:2024 §4.2.1.1.1 and §4.2.1.3.

#import "../../common/components/gender.typ": ending_for_gender
#import "../../common/components/text.typ": capitalize_first_letter_of_content
#import "../../common/components/validation.typ": (
  require_array, require_content, require_dictionary_fields, require_one_of, require_optional_content,
)

#let print_nature(
  authors: none,
  organization: none,
  program: none,
  type_of_work: none,
  degree: none,
  topic: none,
  area_of_concentration: none,
) = {
  require_array(authors, "authors", allow_empty: false)
  for author_index in range(authors.len()) {
    let author_record = authors.at(author_index)
    require_dictionary_fields(
      author_record,
      "authors[" + str(author_index) + "]",
      ("gender",),
      allowed_fields: ("first_name", "middle_name", "last_name", "gender"),
    )
    require_one_of(author_record.gender, "authors[" + str(author_index) + "].gender", ("m", "f"))
    for author_field_name in ("first_name", "middle_name", "last_name") {
      if author_field_name in author_record {
        require_optional_content(
          author_record.at(author_field_name),
          "authors[" + str(author_index) + "]." + author_field_name,
        )
      }
    }
  }
  require_dictionary_fields(organization, "organization", ("name", "gender"), allowed_fields: ("name", "gender"))
  require_dictionary_fields(program, "program", ("name", "gender"), allowed_fields: ("name", "gender"))
  require_dictionary_fields(type_of_work, "type_of_work", ("name", "gender"), allowed_fields: ("name", "gender"))
  require_dictionary_fields(degree, "degree", ("title",), allowed_fields: ("name", "title"))
  require_dictionary_fields(
    degree.title,
    "degree.title",
    ("masculine", "feminine"),
    allowed_fields: ("masculine", "feminine"),
  )

  require_content(organization.name, "organization.name")
  require_content(program.name, "program.name")
  require_content(type_of_work.name, "type_of_work.name")
  require_content(topic, "topic")
  require_content(degree.title.masculine, "degree.title.masculine")
  require_content(degree.title.feminine, "degree.title.feminine")
  require_one_of(organization.gender, "organization.gender", ("m", "f"))
  require_one_of(program.gender, "program.gender", ("m", "f"))
  require_one_of(type_of_work.gender, "type_of_work.gender", ("m", "f"))
  if area_of_concentration != none { require_content(area_of_concentration, "area_of_concentration") }

  let gender_ending_of_work_type = ending_for_gender(gender: type_of_work.gender)
  let preposition_of_program = if program.gender == "m" { "ao" } else { "à" }

  let title_of_degree = degree.title.feminine
  for author_record in authors {
    if author_record.gender == "m" {
      title_of_degree = degree.title.masculine
      break
    }
  }

  [
    #capitalize_first_letter_of_content(type_of_work.name)
    apresentad#gender_ending_of_work_type
    #preposition_of_program
    #program.name
    d#ending_for_gender(gender: organization.gender)
    #organization.name
    como requisito parcial
    à obtenção do título de
    #capitalize_first_letter_of_content(title_of_degree) em
    #topic.
    #if area_of_concentration != none [
      Área de concentração: #area_of_concentration.
    ]
  ]
}

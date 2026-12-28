// # Title page. Folha de rosto.
// NBR 14724:2024 4.2.1.1.1

#import "../../../common/components/font_family.typ": font_family_for_highlighted_text_state
#import "../../../common/components/title.typ": print_title
#import "../../../common/style.typ": (
  font_size_for_smaller_text, simple_leading_for_smaller_text, simple_spacing_for_smaller_text,
)
#import "../../components/advisors.typ": print_advisors
#import "../../components/heading.typ": not_start_on_new_page
#import "../../components/nature.typ": print_nature
#import "../../components/page.typ": not_number_page
#import "../../components/people.typ": print_people
#import "../../../common/components/document_metadata.typ": validate_document_metadata
#import "../../../common/components/validation.typ": (
  require_array, require_content, require_dictionary, require_dictionary_fields, require_one_of,
  require_optional_one_of,
)

#let include_title_page(
  authors: none,
  document_metadata: none,
  volume_number: none,
  organization: none,
  program: none,
  type_of_work: none,
  degree: none,
  degree_topic: none,
  area_of_concentration: none,
  advisors: none,
  address: none,
  year: none,
  custom_nature: none,
) = context {
  require_array(authors, "authors", allow_empty: false)
  require_dictionary(document_metadata, "document_metadata")
  validate_document_metadata(document_metadata: document_metadata, profile: "academic_work")
  require_dictionary_fields(organization, "organization", ("name",), allowed_fields: ("name", "gender"))
  require_content(organization.name, "organization.name")
  if custom_nature == none {
    require_one_of(organization.at("gender", default: none), "organization.gender", ("m", "f"))
  } else if "gender" in organization {
    require_optional_one_of(organization.gender, "organization.gender", ("m", "f"))
  }
  require_array(advisors, "advisors", allow_empty: false)
  require_content(address, "address")
  require_content(year, "year")
  if volume_number != none { require_content(volume_number, "volume_number") }
  if area_of_concentration != none { require_content(area_of_concentration, "area_of_concentration") }
  if custom_nature != none { require_content(custom_nature, "custom_nature") }
  if program != none {
    require_dictionary_fields(program, "program", ("name", "gender"), allowed_fields: ("name", "gender"))
    require_content(program.name, "program.name")
    require_one_of(program.gender, "program.gender", ("m", "f"))
  }
  if type_of_work != none {
    require_dictionary_fields(type_of_work, "type_of_work", ("name", "gender"), allowed_fields: ("name", "gender"))
    require_content(type_of_work.name, "type_of_work.name")
    require_one_of(type_of_work.gender, "type_of_work.gender", ("m", "f"))
  }
  if degree != none {
    require_dictionary_fields(degree, "degree", ("name", "title"), allowed_fields: ("name", "title"))
    require_content(degree.name, "degree.name")
    require_dictionary_fields(
      degree.title,
      "degree.title",
      ("masculine", "feminine"),
      allowed_fields: ("masculine", "feminine"),
    )
    require_content(degree.title.masculine, "degree.title.masculine")
    require_content(degree.title.feminine, "degree.title.feminine")
  }
  if degree_topic != none { require_content(degree_topic, "degree_topic") }
  if custom_nature == none {
    require_dictionary_fields(program, "program", ("name", "gender"), allowed_fields: ("name", "gender"))
    require_dictionary_fields(type_of_work, "type_of_work", ("name", "gender"), allowed_fields: ("name", "gender"))
    require_dictionary_fields(degree, "degree", ("name", "title"), allowed_fields: ("name", "title"))
    require_content(degree_topic, "degree_topic")
  }

  not_number_page(
    not_start_on_new_page()[
      #page()[
        #set align(center)
        #set text(
          font: font_family_for_highlighted_text_state.get(),
        )

        // Authors
        #strong[
          #print_people(people: authors)
        ]

        #v(1fr)

        // Render the main and translated titles through the same language-aware API.
        #print_title(
          title_language_metadata: document_metadata.main_language,
          main_language: document_metadata.main_language,
        )
        #for foreign_language in document_metadata.foreign_languages [
          #parbreak()
          #print_title(
            title_language_metadata: foreign_language,
            main_language: document_metadata.main_language,
          )
        ]

        #if volume_number != none [
          Volume #volume_number
          #parbreak()
        ]

        #v(1fr)

        #align(end)[
          #box(width: 50%)[
            #set align(start)
            #set text(size: font_size_for_smaller_text)
            #set par(leading: simple_leading_for_smaller_text, spacing: simple_spacing_for_smaller_text)
            #if custom_nature != none [
              #custom_nature
            ] else [
              #print_nature(
                authors: authors,
                organization: organization,
                program: program,
                type_of_work: type_of_work,
                degree: degree,
                degree_topic: degree_topic,
                area_of_concentration: area_of_concentration,
              )
            ]
          ]
        ]

        #v(1fr)

        // Advisors
        #align(start)[
          #set par(first-line-indent: 0cm)
          #print_advisors(advisors: advisors)
        ]

        #v(1fr)

        // Publishing information
        #address
        #linebreak()
        #year
      ]
    ],
  )
}

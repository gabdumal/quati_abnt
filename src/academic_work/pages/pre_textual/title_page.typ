// # Title page. Folha de rosto.
// NBR 14724:2024 4.2.1.1.1

#import "../../../common/components/font_family.typ": font_family_of_highlighted_text_state
#import "../../../common/components/title.typ": print_title_for_document
#import "../../../common/style.typ": (
  font_size_of_smaller_text, line_leading_of_smaller_text
)
#import "../../components/advisors.typ": print_advisors_for_academic_work
#import "../../components/heading.typ": allow_content_to_continue_on_page
#import "../../components/nature.typ": print_nature_for_academic_work
#import "../../components/page.typ": suppress_page_number_for_page
#import "../../components/people.typ": print_people_for_academic_work
#import "../../../common/components/document_metadata.typ": validate_metadata_for_document
#import "../../../common/components/validation.typ": (
  require_array, require_content, require_dictionary, require_dictionary_fields, require_one_of,
  require_optional_one_of,
)

#let include_page_for_title(
  authors: none,
  metadata: none,
  volume_number: none,
  organization: none,
  program: none,
  type_of_work: none,
  degree: none,
  topic: none,
  area_of_concentration: none,
  advisors: none,
  publication_address: none,
  publication_year: none,
  custom_nature: none,
) = context {
  require_array(authors, "authors", allow_empty: false)
  require_dictionary(metadata, "metadata")
  validate_metadata_for_document(metadata: metadata, profile: "academic_work")
  require_dictionary_fields(organization, "organization", ("name",), allowed_fields: ("name", "gender"))
  require_content(organization.name, "organization.name")
  if custom_nature == none {
    require_one_of(organization.at("gender", default: none), "organization.gender", ("m", "f"))
  } else if "gender" in organization {
    require_optional_one_of(organization.gender, "organization.gender", ("m", "f"))
  }
  require_array(advisors, "advisors", allow_empty: false)
  require_content(publication_address, "publication_address")
  require_content(publication_year, "publication_year")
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
  if topic != none { require_content(topic, "topic") }
  if custom_nature == none {
    require_dictionary_fields(program, "program", ("name", "gender"), allowed_fields: ("name", "gender"))
    require_dictionary_fields(type_of_work, "type_of_work", ("name", "gender"), allowed_fields: ("name", "gender"))
    require_dictionary_fields(degree, "degree", ("name", "title"), allowed_fields: ("name", "title"))
    require_content(topic, "topic")
  }

  suppress_page_number_for_page(
    allow_content_to_continue_on_page()[
      #page()[
        #set align(center)
        #set par(spacing: 0pt)
        #set text(
          font: font_family_of_highlighted_text_state.get(),
        )

        // Authors
        #strong[
          #print_people_for_academic_work(people: authors)
        ]

        #v(1fr)

        // Render the main and translated titles through the same language-aware API.
        #print_title_for_document(
          metadata_of_title: metadata.main_language,
          metadata_of_main_language: metadata.main_language,
        )
        #for foreign_language in metadata.foreign_languages [
          #parbreak()
          #print_title_for_document(
            metadata_of_title: foreign_language,
            metadata_of_main_language: metadata.main_language,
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
            #set text(size: font_size_of_smaller_text)
            #set par(leading: line_leading_of_smaller_text, spacing: 0pt)
            #if custom_nature != none [
              #custom_nature
            ] else [
              #print_nature_for_academic_work(
                authors: authors,
                organization: organization,
                program: program,
                type_of_work: type_of_work,
                degree: degree,
                topic: topic,
                area_of_concentration: area_of_concentration,
              )
            ]
          ]
        ]

        #v(1fr)

        // Advisors
        #align(start)[
          #set par(first-line-indent: 0cm)
          #print_advisors_for_academic_work(advisors: advisors)
        ]

        #v(1fr)

        // Publishing information
        #publication_address
        #linebreak()
        #publication_year
      ]
    ],
  )
}

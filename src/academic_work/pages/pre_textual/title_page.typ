// # Title page. Folha de rosto.
// NBR 14724:2024 §4.2.1.1.1.

#import "../../../common/components/title.typ": print_title
#import "../../../common/style.typ": (
  font_size_of_smaller_text, line_leading_of_simple_text, paragraph_spacing_of_simple_text,
)
#import "../../components/advisors.typ": print_advisors
#import "../../components/nature.typ": print_nature
#import "../../components/page.typ": suppress_page_number_for_page
#import "../../components/people.typ": print_people
#import "../../../common/components/document_metadata.typ": validate_metadata
#import "../../../common/components/validation.typ": (
  require_array, require_content, require_dictionary, require_dictionary_fields, require_font_family, require_one_of,
  require_optional_one_of, require_positive_integer,
)

#let include_page_for_title(
  metadata,
  font_family_of_highlighted_text: none,
  first_page_number: 1,
) = context {
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_positive_integer(first_page_number, "first_page_number")
  require_dictionary(metadata, "metadata")
  validate_metadata(metadata, profile: "academic_work")

  let authors = metadata.authors
  let volume_number = metadata.volume_number
  let organization = metadata.organization
  let program = metadata.program
  let type_of_work = metadata.type_of_work
  let degree = metadata.degree
  let topic = metadata.degree_topic
  let area_of_concentration = metadata.area_of_concentration
  let advisors = metadata.advisors
  let publication_address = metadata.address
  let publication_year = metadata.year
  let custom_nature = metadata.custom_nature

  require_array(authors, "metadata.authors", allow_empty: false)
  require_dictionary_fields(organization, "metadata.organization", ("name",), allowed_fields: ("name", "gender"))
  require_content(organization.name, "metadata.organization.name")
  if custom_nature == none {
    require_one_of(organization.at("gender", default: none), "metadata.organization.gender", ("m", "f"))
  } else if "gender" in organization {
    require_optional_one_of(organization.gender, "metadata.organization.gender", ("m", "f"))
  }
  require_array(advisors, "metadata.advisors", allow_empty: false)
  require_content(publication_address, "metadata.address")
  require_content(publication_year, "metadata.year")
  if volume_number != none { require_content(volume_number, "metadata.volume_number") }
  if area_of_concentration != none { require_content(area_of_concentration, "metadata.area_of_concentration") }
  if custom_nature != none { require_content(custom_nature, "metadata.custom_nature") }
  if program != none {
    require_dictionary_fields(program, "metadata.program", ("name", "gender"), allowed_fields: ("name", "gender"))
    require_content(program.name, "metadata.program.name")
    require_one_of(program.gender, "metadata.program.gender", ("m", "f"))
  }
  if type_of_work != none {
    require_dictionary_fields(
      type_of_work,
      "metadata.type_of_work",
      ("name", "gender"),
      allowed_fields: ("name", "gender"),
    )
    require_content(type_of_work.name, "metadata.type_of_work.name")
    require_one_of(type_of_work.gender, "metadata.type_of_work.gender", ("m", "f"))
  }
  if degree != none {
    require_dictionary_fields(degree, "metadata.degree", ("name", "title"), allowed_fields: ("name", "title"))
    require_content(degree.name, "metadata.degree.name")
    require_dictionary_fields(
      degree.title,
      "metadata.degree.title",
      ("masculine", "feminine"),
      allowed_fields: ("masculine", "feminine"),
    )
    require_content(degree.title.masculine, "metadata.degree.title.masculine")
    require_content(degree.title.feminine, "metadata.degree.title.feminine")
  }
  if topic != none { require_content(topic, "metadata.degree_topic") }
  if custom_nature == none {
    require_dictionary_fields(program, "metadata.program", ("name", "gender"), allowed_fields: ("name", "gender"))
    require_dictionary_fields(
      type_of_work,
      "metadata.type_of_work",
      ("name", "gender"),
      allowed_fields: ("name", "gender"),
    )
    require_dictionary_fields(degree, "metadata.degree", ("name", "title"), allowed_fields: ("name", "title"))
    require_content(topic, "metadata.degree_topic")
  }

  suppress_page_number_for_page(
    [
      #page()[
        // NBR 14724:2024 §5.3. The page count starts at the title page, regardless of the cover's physical pages.
        #counter(page).update(first_page_number)
        #set align(center)
        #set text(
          font: font_family_of_highlighted_text,
        )

        // Authors.
        #text(weight: "bold")[
          #print_people(authors)
        ]

        #v(1fr)

        // Render the main and translated titles through the same language-aware API.
        #print_title(
          metadata_of_title: metadata.main_language,
          metadata_of_main_language: metadata.main_language,
        )
        #for foreign_language in metadata.foreign_languages [
          #parbreak()
          #print_title(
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
            #set par(
              leading: line_leading_of_simple_text,
              spacing: paragraph_spacing_of_simple_text,
            )
            #if custom_nature != none [
              #custom_nature
            ] else [
              #print_nature(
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

        // Advisors.
        #align(start)[
          #set par(first-line-indent: 0cm)
          #print_advisors(advisors)
        ]

        #v(1fr)

        // Publication information.
        #publication_address
        #linebreak()
        #publication_year
      ]
    ],
  )
}

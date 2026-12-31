// # Title page. Folha de rosto.
// NBR 14724:2024 §4.2.1.1.1.

#import "../../../common/components/title.typ": print_title
#import "../../../common/style.typ": font_size_of_smaller_text, line_leading_of_smaller_text
#import "../../components/advisors.typ": print_advisors
#import "../../components/nature.typ": print_nature
#import "../../components/page.typ": suppress_page_number_for_page
#import "../../components/people.typ": print_people
#import "../../../common/components/document_metadata.typ": validate_metadata
#import "../../../common/components/validation.typ": (
  require_array, require_content, require_dictionary, require_dictionary_fields, require_one_of,
  require_font_family, require_optional_one_of, require_positive_integer,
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
  font_family_of_highlighted_text: none,
  first_page_number: 1,
) = context {
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_positive_integer(first_page_number, "first_page_number")
  require_array(authors, "authors", allow_empty: false)
  require_dictionary(metadata, "metadata")
  validate_metadata(metadata, profile: "academic_work")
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
    [
      #page()[
        // NBR 14724:2024 §5.3. The page count starts at the title page, regardless of the cover's physical pages.
        #counter(page).update(first_page_number)
        #set align(center)
        #set par(spacing: 0pt)
        #set text(
          font: font_family_of_highlighted_text,
        )

        // Authors.
        #strong[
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
            #set par(leading: line_leading_of_smaller_text, spacing: 0pt)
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

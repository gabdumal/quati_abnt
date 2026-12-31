// # Cover. Capa.
// NBR 14724:2024 §4.1.1.

#import "../../../common/components/title.typ": content_for_title, print_title
#import "../../../common/components/heading.typ": register_pdf_bookmark
#import "../../components/institutional_information.typ": print_institutional_information
#import "../../components/page.typ": suppress_page_number_for_page
#import "../../components/people.typ": print_people
#import "../../../common/components/document_metadata.typ": validate_metadata
#import "../../../common/components/validation.typ": (
  require_array, require_boolean, require_content, require_dictionary, require_dictionary_fields, require_font_family,
  require_optional_one_of,
)

#let include_page_for_cover(
  metadata,
  font_family_of_highlighted_text: none,
  print_on_both_sides: false,
) = context {
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_boolean(print_on_both_sides, "print_on_both_sides")
  require_dictionary(metadata, "metadata")
  validate_metadata(metadata, profile: "academic_work")
  let authors = metadata.authors
  let organization = metadata.organization
  let institution = metadata.institution
  let program = metadata.program
  let volume_number = metadata.volume_number
  let publication_address = metadata.address
  let publication_year = metadata.year
  require_array(authors, "metadata.authors", allow_empty: false)
  require_dictionary_fields(organization, "metadata.organization", ("name",), allowed_fields: ("name", "gender"))
  require_content(organization.name, "metadata.organization.name")
  if "gender" in organization {
    require_optional_one_of(organization.gender, "metadata.organization.gender", ("m", "f"))
  }
  require_content(publication_address, "metadata.address")
  require_content(publication_year, "metadata.year")
  if institution != none {
    require_dictionary_fields(institution, "metadata.institution", ("name",), allowed_fields: ("name", "gender"))
    require_content(institution.name, "metadata.institution.name")
    if "gender" in institution {
      require_optional_one_of(institution.gender, "metadata.institution.gender", ("m", "f"))
    }
  }
  if program != none {
    require_dictionary_fields(program, "metadata.program", ("name",), allowed_fields: ("name", "gender"))
    require_content(program.name, "metadata.program.name")
    if "gender" in program { require_optional_one_of(program.gender, "metadata.program.gender", ("m", "f")) }
  }
  if volume_number != none { require_content(volume_number, "metadata.volume_number") }

  suppress_page_number_for_page(
    [
      #page()[
        #set align(center)
        #set par(spacing: 0pt)
        #set text(
          font: font_family_of_highlighted_text,
        )

        // Institutional information.
        #text(
          weight: "bold",
        )[
          #print_institutional_information(
            organization: organization,
            program: program,
            institution: institution,
          )
        ]

        #v(0.5fr)

        // Authors.
        #text(weight: "bold")[
          #print_people(authors)
        ]

        #v(0.5fr)

        // Cover titles belong in PDF navigation, not the printed table of contents.
        #register_pdf_bookmark(
          content_for_title(metadata_of_title: metadata.main_language),
        )
        #print_title(
          metadata_of_title: metadata.main_language,
          metadata_of_main_language: metadata.main_language,
        )

        #v(1fr)

        // Publication information.
        #if volume_number != none [
          Volume #volume_number
          #linebreak()
        ]
        #publication_address
        #linebreak()
        #publication_year
      ]

      #if print_on_both_sides {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

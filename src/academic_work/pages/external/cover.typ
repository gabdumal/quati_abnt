// # Cover. Capa.
// NBR 14724:2024 4.1.1

#import "../../../common/components/font_family.typ": font_family_of_highlighted_text_state
#import "../../../common/components/title.typ": content_for_title, print_title
#import "../../../common/components/heading.typ": register_pdf_bookmark_for_document
#import "../../components/heading.typ": allow_content_to_continue_on_page
#import "../../components/institutional_information.typ": print_institutional_information_for_academic_work
#import "../../components/page.typ": (
  exclude_page_from_document_page_count, state_for_odd_page_filtering, suppress_page_number_for_page,
)
#import "../../components/people.typ": print_people_for_academic_work
#import "../../../common/components/document_metadata.typ": validate_metadata_for_document
#import "../../../common/components/validation.typ": (
  require_array, require_content, require_dictionary, require_dictionary_fields, require_optional_one_of,
)

#let include_page_for_cover(
  organization: none,
  institution: none,
  program: none,
  authors: none,
  metadata: none,
  volume_number: none,
  publication_address: none,
  publication_year: none,
) = context {
  require_array(authors, "authors", allow_empty: false)
  require_dictionary_fields(organization, "organization", ("name",), allowed_fields: ("name", "gender"))
  require_content(organization.name, "organization.name")
  if "gender" in organization { require_optional_one_of(organization.gender, "organization.gender", ("m", "f")) }
  require_dictionary(metadata, "metadata")
  validate_metadata_for_document(metadata: metadata, profile: "academic_work")
  require_content(publication_address, "publication_address")
  require_content(publication_year, "publication_year")
  if institution != none {
    require_dictionary_fields(institution, "institution", ("name",), allowed_fields: ("name", "gender"))
    require_content(institution.name, "institution.name")
    if "gender" in institution { require_optional_one_of(institution.gender, "institution.gender", ("m", "f")) }
  }
  if program != none {
    require_dictionary_fields(program, "program", ("name",), allowed_fields: ("name", "gender"))
    require_content(program.name, "program.name")
    if "gender" in program { require_optional_one_of(program.gender, "program.gender", ("m", "f")) }
  }
  if volume_number != none { require_content(volume_number, "volume_number") }

  suppress_page_number_for_page(
    exclude_page_from_document_page_count(
      allow_content_to_continue_on_page()[
        #page()[
          #set align(center)
          #set par(spacing: 0pt)
          #set text(
            font: font_family_of_highlighted_text_state.get(),
          )

          // Institutional information
          #text(
            weight: "bold",
          )[
            #print_institutional_information_for_academic_work(
              organization: organization,
              program: program,
              institution: institution,
            )
          ]

          #v(0.5fr)

          // Authors
          #strong[
            #print_people_for_academic_work(
              people: authors,
            )
          ]

          #v(0.5fr)

          // Cover titles belong in PDF navigation, not the printed table of contents.
          #register_pdf_bookmark_for_document(
            content_for_title(metadata_of_title: metadata.main_language),
          )
          #print_title(
            metadata_of_title: metadata.main_language,
            metadata_of_main_language: metadata.main_language,
          )

          #v(1fr)

          // Publishing information
          #if volume_number != none [
            Volume #volume_number
            #parbreak()
          ]
          #publication_address
          #linebreak()
          #publication_year
        ]

        #if not state_for_odd_page_filtering.get() {
          pagebreak(weak: true, to: "odd")
        }
      ],
    ),
  )
}

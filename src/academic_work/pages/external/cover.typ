// # Cover. Capa.
// NBR 14724:2024 4.1.1

#import "../../../common/components/font_family.typ": font_family_for_highlighted_text_state
#import "../../../common/components/title.typ": get_title_content, print_title
#import "../../components/heading.typ": not_start_on_new_page
#import "../../components/institutional_information.typ": print_institutional_information
#import "../../components/page.typ": not_count_page, not_number_page, should_consider_only_odd_pages
#import "../../components/people.typ": print_people
#import "../../../common/components/document_metadata.typ": validate_document_metadata
#import "../../../common/components/validation.typ": (
  require_array, require_content, require_dictionary, require_dictionary_fields, require_optional_one_of,
)

#let include_cover(
  organization: none,
  institution: none,
  program: none,
  authors: none,
  document_metadata: none,
  volume_number: none,
  address: none,
  year: none,
) = context {
  require_array(authors, "authors", allow_empty: false)
  require_dictionary_fields(organization, "organization", ("name",), allowed_fields: ("name", "gender"))
  require_content(organization.name, "organization.name")
  if "gender" in organization { require_optional_one_of(organization.gender, "organization.gender", ("m", "f")) }
  require_dictionary(document_metadata, "document_metadata")
  validate_document_metadata(document_metadata: document_metadata, profile: "academic_work")
  require_content(address, "address")
  require_content(year, "year")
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

  not_number_page(
    not_count_page(
      not_start_on_new_page()[
        #page()[
          #set align(center)
          #set par(spacing: 0pt)
          #set text(
            font: font_family_for_highlighted_text_state.get(),
          )

          // Institutional information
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

          // Authors
          #strong[
            #print_people(
              people: authors,
            )
          ]

          #v(0.5fr)

          // Cover titles belong in PDF navigation, not the printed table of contents.
          #hide[#heading(numbering: none, outlined: false, bookmarked: true)[#get_title_content(title_language_metadata: document_metadata.main_language)]]
          #print_title(
            title_language_metadata: document_metadata.main_language,
            main_language: document_metadata.main_language,
          )

          #v(1fr)

          // Publishing information
          #if volume_number != none [
            Volume #volume_number
            #parbreak()
          ]
          #address
          #linebreak()
          #year
        ]

        #if not should_consider_only_odd_pages.get() {
          pagebreak(weak: true, to: "odd")
        }
      ],
    ),
  )
}

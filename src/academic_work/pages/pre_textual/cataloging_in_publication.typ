// # Cataloging-in-publication. Ficha catalográfica.
// NBR 14724:2024 §4.2.1.1.2.

#import "../../../common/components/text.typ": capitalize_first_letter
#import "../../../common/components/document_metadata.typ": abstract_for_language, validate_metadata
#import "../../../common/components/title.typ": print_title
#import "../../../common/components/validation.typ": (
  require_array, require_content, require_dictionary, require_dictionary_fields, require_font_family,
  require_optional_one_of, require_positive_integer,
)
#import "../../../common/style.typ": (
  font_size_of_smaller_text, line_leading_of_simple_text, paragraph_spacing_of_simple_text,
)
#import "../../components/advisors.typ": role_of_advisor, validate_advisor
#import "../../components/page.typ": exclude_content_from_page_count, suppress_page_number_for_page
#import "../../components/people.typ": name_fields_of_person, print_people, print_person

#let define_page_layout(
  metadata: none,
  font_family_of_highlighted_text: none,
  first_page_number: none,
) = {
  let authors = metadata.authors
  let volume_number = metadata.volume_number
  let publication_address = metadata.address
  let publication_year = metadata.year
  let advisors = metadata.advisors
  let type_of_work = metadata.type_of_work
  let degree = metadata.degree
  let organization = metadata.organization
  let institution = metadata.institution
  let program = metadata.program

  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_positive_integer(first_page_number, "first_page_number")

  page()[
    #exclude_content_from_page_count(
      first_page_number: first_page_number,
    )[
      #set align(center + bottom)
      #set text(
        font: font_family_of_highlighted_text,
        size: font_size_of_smaller_text,
      )
      #set par(
        first-line-indent: 0.5cm,
        leading: line_leading_of_simple_text,
        spacing: paragraph_spacing_of_simple_text,
      )

      #box(
        stroke: (thickness: auto),
        width: 14.5cm,
        height: 10.2cm,
        inset: (
          x: 1.1cm,
          y: 0.5cm,
        ),
      )[
        #set align(start + horizon)

        #print_person(authors.first(), surname_first: true).
        #parbreak()

        #print_title(
          metadata_of_title: metadata.main_language,
          metadata_of_main_language: metadata.main_language,
          bold: false,
        )
        #sym.slash
        #print_people(authors).
        #sym.dash.en
        #if volume_number != none { "v. " + volume_number + sym.space + sym.dash.en }
        #publication_address,
        #publication_year.

        #context {
          // NBR 14724:2024 §4.2.1.1.2. The generated cataloging record describes the extent in pages.
          let counted_pages = counter(page).final().first() - first_page_number + 1
          str(counted_pages) + " p."
        }
        #if (counter(figure.where(kind: image)).final().first() > 0) [: il.]
        #parbreak()#linebreak()

        #let advisor_is_first_in_list = true
        #for advisor_record in advisors {
          [
            #capitalize_first_letter(
              role_of_advisor(
                gender: advisor_record.gender,
                co_advisor: not advisor_is_first_in_list,
              ),
            ):
            #print_person(
              name_fields_of_person(
                advisor_record,
                validation_path: "metadata.advisors",
              ),
            )
            #parbreak()
          ]
          advisor_is_first_in_list = false
        }

        #type_of_work.name
        (#degree.name)
        #sym.dash.en
        #organization.name#if institution != none { [, #institution.name] }.
        #if program != none { [#program.name,] }
        #if volume_number != none { "v. " + volume_number + sym.comma }
        #publication_year.
        #parbreak()#linebreak()

        #let metadata_of_abstract_for_main_language = abstract_for_language(
          metadata,
          language_tag: metadata.main_language.language,
        )
        #let keyword_number = 1
        #for keyword_content in metadata_of_abstract_for_main_language.keywords {
          numbering("1. ", keyword_number)
          [#capitalize_first_letter(keyword_content). ]
          keyword_number += 1
        }
        #let cataloging_note_number = 1
        #for advisor_record in advisors {
          numbering("I. ", cataloging_note_number)
          [#print_person(
              name_fields_of_person(advisor_record, validation_path: "metadata.advisors"),
              surname_first: true,
            ),
            #if cataloging_note_number > 1 { "co" }orient.
          ]
          cataloging_note_number += 1
        }
        #if institution != none {
          numbering("I. ", cataloging_note_number)
          [#institution.name.]
          cataloging_note_number += 1
        }
        #{
          numbering("I. ", cataloging_note_number)
          [Título.]
        }
      ]
    ]
  ]
}


#let include_page_for_cataloging_in_publication(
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
  let publication_address = metadata.address
  let publication_year = metadata.year
  let advisors = metadata.advisors
  let type_of_work = metadata.type_of_work
  let degree = metadata.degree
  let organization = metadata.organization
  let institution = metadata.institution
  let program = metadata.program
  require_array(authors, "metadata.authors", allow_empty: false)
  require_content(publication_address, "metadata.address")
  require_content(publication_year, "metadata.year")
  require_array(advisors, "metadata.advisors", allow_empty: false)
  for advisor_index in range(advisors.len()) {
    validate_advisor(advisors.at(advisor_index), validation_path: "metadata.advisors[" + str(advisor_index) + "]")
  }
  require_dictionary_fields(type_of_work, "metadata.type_of_work", ("name",), allowed_fields: ("name", "gender"))
  require_content(type_of_work.name, "metadata.type_of_work.name")
  if "gender" in type_of_work {
    require_optional_one_of(type_of_work.gender, "metadata.type_of_work.gender", ("m", "f"))
  }
  require_dictionary_fields(degree, "metadata.degree", ("name",), allowed_fields: ("name", "title"))
  require_content(degree.name, "metadata.degree.name")
  if "title" in degree and degree.title != none {
    require_dictionary_fields(
      degree.title,
      "metadata.degree.title",
      ("masculine", "feminine"),
      allowed_fields: ("masculine", "feminine"),
    )
    require_content(degree.title.masculine, "metadata.degree.title.masculine")
    require_content(degree.title.feminine, "metadata.degree.title.feminine")
  }
  require_dictionary_fields(organization, "metadata.organization", ("name",), allowed_fields: ("name", "gender"))
  require_content(organization.name, "metadata.organization.name")
  if "gender" in organization {
    require_optional_one_of(organization.gender, "metadata.organization.gender", ("m", "f"))
  }
  if volume_number != none { require_content(volume_number, "metadata.volume_number") }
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

  suppress_page_number_for_page(
    [
      #define_page_layout(
        metadata: metadata,
        font_family_of_highlighted_text: font_family_of_highlighted_text,
        first_page_number: first_page_number,
      )
    ],
  )
}


#let include_page_for_custom_cataloging_in_publication(
  body,
  font_family_of_highlighted_text: none,
  first_page_number: 1,
) = context {
  require_content(body, "body")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_positive_integer(first_page_number, "first_page_number")
  set page(
    margin: 0cm,
  )
  set text(
    font: font_family_of_highlighted_text,
  )

  suppress_page_number_for_page(
    [
      #page()[
        #exclude_content_from_page_count(
          body,
          first_page_number: first_page_number,
        )
      ]
    ],
  )
}

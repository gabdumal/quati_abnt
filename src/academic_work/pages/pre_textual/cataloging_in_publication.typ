// # Cataloging-in-publication. Ficha catalográfica.
// NBR 14724:2024 4.2.1.1.2.

#import "../../../common/components/font_family.typ": font_family_of_highlighted_text_state
#import "../../../common/components/text.typ": capitalize_first_letter_of_content
#import "../../../common/components/document_metadata.typ": abstract_for_language, validate_metadata_for_document
#import "../../../common/components/title.typ": print_title
#import "../../../common/components/validation.typ": (
  require_array, require_content, require_dictionary, require_dictionary_fields, require_optional_one_of,
)
#import "../../../common/style.typ": font_size_of_smaller_text, line_leading_of_smaller_text
#import "../../components/advisors.typ": role_of_advisor, validate_advisor_for_document
#import "../../components/heading.typ": allow_content_to_continue_on_page
#import "../../components/page.typ": (
  exclude_page_from_document_page_count, page_counter_of_document, state_for_odd_page_filtering,
  suppress_page_number_for_page,
)
#import "../../components/people.typ": (
  name_fields_of_person, print_people_for_academic_work, print_person_for_academic_work,
)

#let define_page_layout(
  authors: none,
  metadata: none,
  volume_number: none,
  publication_address: none,
  publication_year: none,
  advisors: none,
  type_of_work: none,
  degree: none,
  organization: none,
  institution: none,
  program: none,
) = page()[
  #set align(center + bottom)
  #set text(
    font: font_family_of_highlighted_text_state.get(),
    size: font_size_of_smaller_text,
  )
  #set par(first-line-indent: 0.5cm, leading: line_leading_of_smaller_text, spacing: 0pt)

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

    #print_person_for_academic_work(person: authors.first(), surname_first: true).
    #parbreak()

    #print_title(
      metadata_of_title: metadata.main_language,
      metadata_of_main_language: metadata.main_language,
      bold: false,
    )
    #sym.slash
    #print_people_for_academic_work(people: authors).
    #sym.dash.en
    #if volume_number != none { "v. " + volume_number + sym.space + sym.dash.en }
    #publication_address,
    #publication_year.

    #context { page_counter_of_document.final() }
    #if state_for_odd_page_filtering.get() [f.] else [p.]
    #if (counter(figure.where(kind: image)).final().first() > 0) [: il.]
    #parbreak()#linebreak()

    #let advisor_is_first_in_list = true
    #for advisor_record in advisors {
      [
        #capitalize_first_letter_of_content(
          role_of_advisor(
            gender: advisor_record.gender,
            co_advisor: not advisor_is_first_in_list,
          ),
        ):
        #print_person_for_academic_work(
          person: name_fields_of_person(
            person: advisor_record,
            validation_path: "advisor",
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
      metadata: metadata,
      language_tag: metadata.main_language.language,
    )
    #let keyword_number = 1
    #for keyword_content in metadata_of_abstract_for_main_language.keywords {
      numbering("1. ", keyword_number)
      [#capitalize_first_letter_of_content(keyword_content). ]
      keyword_number += 1
    }
    #let cataloging_note_number = 1
    #for advisor_record in advisors {
      numbering("I. ", cataloging_note_number)
      [#print_person_for_academic_work(
          person: name_fields_of_person(person: advisor_record, validation_path: "advisor"),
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

#let include_page_for_cataloging_in_publication(
  authors: none,
  metadata: none,
  volume_number: none,
  publication_address: none,
  publication_year: none,
  advisors: none,
  type_of_work: none,
  degree: none,
  organization: none,
  institution: none,
  program: none,
) = context {
  require_array(authors, "authors", allow_empty: false)
  require_dictionary(metadata, "metadata")
  validate_metadata_for_document(metadata: metadata, profile: "academic_work")
  require_content(publication_address, "publication_address")
  require_content(publication_year, "publication_year")
  require_array(advisors, "advisors", allow_empty: false)
  for advisor_index in range(advisors.len()) {
    validate_advisor_for_document(advisors.at(advisor_index), validation_path: "advisors[" + str(advisor_index) + "]")
  }
  require_dictionary_fields(type_of_work, "type_of_work", ("name",), allowed_fields: ("name", "gender"))
  require_content(type_of_work.name, "type_of_work.name")
  if "gender" in type_of_work { require_optional_one_of(type_of_work.gender, "type_of_work.gender", ("m", "f")) }
  require_dictionary_fields(degree, "degree", ("name",), allowed_fields: ("name", "title"))
  require_content(degree.name, "degree.name")
  if "title" in degree and degree.title != none {
    require_dictionary_fields(
      degree.title,
      "degree.title",
      ("masculine", "feminine"),
      allowed_fields: ("masculine", "feminine"),
    )
    require_content(degree.title.masculine, "degree.title.masculine")
    require_content(degree.title.feminine, "degree.title.feminine")
  }
  require_dictionary_fields(organization, "organization", ("name",), allowed_fields: ("name", "gender"))
  require_content(organization.name, "organization.name")
  if "gender" in organization { require_optional_one_of(organization.gender, "organization.gender", ("m", "f")) }
  if volume_number != none { require_content(volume_number, "volume_number") }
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

  suppress_page_number_for_page(
    allow_content_to_continue_on_page()[
      // The UFJF manual (2023), section 2.4, excludes cataloging data from the page count.
      #exclude_page_from_document_page_count(
        define_page_layout(
          authors: authors,
          metadata: metadata,
          volume_number: volume_number,
          publication_address: publication_address,
          publication_year: publication_year,
          advisors: advisors,
          type_of_work: type_of_work,
          degree: degree,
          organization: organization,
          institution: institution,
          program: program,
        ),
      )
    ],
  )
}

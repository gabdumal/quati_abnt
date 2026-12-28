// # Cataloging-in-publication. Ficha catalográfica.
// NBR 14724:2024 4.2.1.1.2.

#import "../../../common/components/font_family.typ": font_family_for_highlighted_text_state
#import "../../../common/components/text.typ": capitalize_first_letter
#import "../../../common/components/document_metadata.typ": get_abstract_for_language, validate_document_metadata
#import "../../../common/components/title.typ": print_title
#import "../../../common/components/validation.typ": (
  require_array, require_content, require_dictionary, require_dictionary_fields, require_optional_one_of,
)
#import "../../../common/style.typ": font_size_for_smaller_text, simple_leading_for_smaller_text
#import "../../components/advisors.typ": get_advisor_role, validate_advisor
#import "../../components/heading.typ": not_start_on_new_page
#import "../../components/page.typ": (
  not_count_page, not_number_page, quantity_of_counted_pages, should_consider_only_odd_pages,
)
#import "../../components/people.typ": get_person_name_fields, print_people, print_person

#let page_definitions(
  authors: none,
  document_metadata: none,
  volume_number: none,
  address: none,
  year: none,
  advisors: none,
  type_of_work: none,
  degree: none,
  organization: none,
  institution: none,
  program: none,
) = page()[
  #set align(center + bottom)
  #set text(
    font: font_family_for_highlighted_text_state.get(),
    size: font_size_for_smaller_text,
  )
  #set par(first-line-indent: 0.5cm, leading: simple_leading_for_smaller_text, spacing: simple_leading_for_smaller_text)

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

    #print_person(person: authors.first(), last_name_first: true).
    #parbreak()

    #print_title(
      title_language_metadata: document_metadata.main_language,
      main_language: document_metadata.main_language,
      with_weight: false,
    )
    #sym.slash
    #print_people(people: authors).
    #sym.dash.en
    #if volume_number != none { "v. " + volume_number + sym.space + sym.dash.en }
    #address,
    #year.

    #context { quantity_of_counted_pages.final() }
    #if should_consider_only_odd_pages.get() [f.] else [p.]
    #if (counter(figure.where(kind: image)).final().first() > 0) [: il.]
    #parbreak()#linebreak()

    #let is_first_advisor = true
    #for advisor in advisors {
      [
        #capitalize_first_letter(
          get_advisor_role(
            gender: advisor.gender,
            is_co_advisor: not is_first_advisor,
          ),
        ):
        #print_person(
          person: get_person_name_fields(
            person: advisor,
            argument_name: "advisor",
          ),
        )
        #parbreak()
      ]
      is_first_advisor = false
    }

    #type_of_work.name
    (#degree.name)
    #sym.dash.en
    #organization.name#if institution != none { [, #institution.name] }.
    #if program != none { [#program.name,] }
    #if volume_number != none { "v. " + volume_number + sym.comma }
    #year.
    #parbreak()#linebreak()

    #let main_language_abstract = get_abstract_for_language(
      document_metadata: document_metadata,
      language_tag: document_metadata.main_language.language,
    )
    #let keywords_counter = 1
    #for keyword in main_language_abstract.keywords {
      numbering("1. ", keywords_counter)
      [#capitalize_first_letter(keyword). ]
      keywords_counter += 1
    }
    #let notes_counter = 1
    #for advisor in advisors {
      numbering("I. ", notes_counter)
      [#print_person(person: get_person_name_fields(person: advisor, argument_name: "advisor"), last_name_first: true),
        #if notes_counter > 1 { "co" }orient.
      ]
      notes_counter += 1
    }
    #if institution != none {
      numbering("I. ", notes_counter)
      [#institution.name.]
      notes_counter += 1
    }
    #{
      numbering("I. ", notes_counter)
      [Título.]
    }
  ]
]

#let include_cataloging_in_publication(
  authors: none,
  document_metadata: none,
  volume_number: none,
  address: none,
  year: none,
  advisors: none,
  type_of_work: none,
  degree: none,
  organization: none,
  institution: none,
  program: none,
) = context {
  require_array(authors, "authors", allow_empty: false)
  require_dictionary(document_metadata, "document_metadata")
  validate_document_metadata(document_metadata: document_metadata, profile: "academic_work")
  require_content(address, "address")
  require_content(year, "year")
  require_array(advisors, "advisors", allow_empty: false)
  for index in range(advisors.len()) {
    validate_advisor(advisors.at(index), argument_name: "advisors[" + str(index) + "]")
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

  not_number_page(
    not_start_on_new_page()[
      // The UFJF manual (2023), section 2.4, excludes cataloging data from the page count.
      #not_count_page(
        page_definitions(
          authors: authors,
          document_metadata: document_metadata,
          volume_number: volume_number,
          address: address,
          year: year,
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

// # Approval page. Folha de aprovação.
// NBR 14724:2024 4.2.1.3, NBR 14724:2024 5.2.4

#import "../../../common/components/font_family.typ": font_family_for_highlighted_text_state
#import "../../../common/components/gender.typ": get_gender_ending
#import "../../../common/components/title.typ": print_title
#import "../../../common/style.typ": (
  font_size_for_larger_text, font_size_for_smaller_text, leading_for_larger_text, simple_leading_for_smaller_text,
  simple_spacing_for_smaller_text, spacing_for_larger_text,
)
#import "../../../common/template.typ": should_use_larger_text_instead_of_uppercase_to_highlight_state
#import "../../components/advisors.typ": get_advisor_role
#import "../../components/examiner.typ": print_examiner
#import "../../components/heading.typ": not_start_on_new_page
#import "../../components/nature.typ": print_nature
#import "../../components/page.typ": not_number_page, should_consider_only_odd_pages
#import "../../components/people.typ": print_people
#import "../../../common/components/document_metadata.typ": validate_document_metadata
#import "../../../common/components/validation.typ": (
  require_array, require_content, require_dictionary, require_dictionary_fields, require_one_of,
  require_optional_content, require_optional_one_of,
)

#let include_approval_page(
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
  examination_committee: none,
  address: none,
  year: none,
  custom_nature: none,
  approval_date: none,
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
  require_dictionary_fields(type_of_work, "type_of_work", ("gender",), allowed_fields: ("name", "gender"))
  require_one_of(type_of_work.gender, "type_of_work.gender", ("m", "f"))
  if "name" in type_of_work { require_optional_content(type_of_work.name, "type_of_work.name") }
  require_array(advisors, "advisors", allow_empty: false)
  require_array(examination_committee, "examination_committee")
  require_content(address, "address")
  require_content(year, "year")
  require_dictionary_fields(
    approval_date,
    "approval_date",
    ("day", "month", "year"),
    allowed_fields: ("day", "month", "year"),
  )
  for field in ("day", "month", "year") {
    require_content(approval_date.at(field, default: none), "approval_date." + field)
  }
  if volume_number != none { require_content(volume_number, "volume_number") }
  if area_of_concentration != none { require_content(area_of_concentration, "area_of_concentration") }
  if custom_nature != none { require_content(custom_nature, "custom_nature") }
  if program != none {
    require_dictionary_fields(program, "program", ("name", "gender"), allowed_fields: ("name", "gender"))
    require_content(program.name, "program.name")
    require_one_of(program.gender, "program.gender", ("m", "f"))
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
    require_dictionary_fields(degree, "degree", ("name", "title"), allowed_fields: ("name", "title"))
    require_content(degree_topic, "degree_topic")
  }

  not_number_page(
    not_start_on_new_page()[
      #page()[
        // Approval page should not have title or numbering.
        #set align(center)
        #set text(
          font: font_family_for_highlighted_text_state.get(),
        )

        // Authors
        #strong[
          #print_people(
            people: authors,
          )
        ]

        #v(0.25fr)

        // Title
        #print_title(
          title_language_metadata: document_metadata.main_language,
          main_language: document_metadata.main_language,
        )

        #if volume_number != none [
          Volume #volume_number
          #parbreak()
        ]

        #v(0.25fr)

        #align(end)[
          #box(width: 50%)[
            #set align(start)
            #set text(
              size: font_size_for_smaller_text,
            )
            #set par(
              leading: simple_leading_for_smaller_text,
              spacing: simple_spacing_for_smaller_text,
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
                degree_topic: degree_topic,
                area_of_concentration: area_of_concentration,
              )
            ]
          ]
        ]

        #v(0.25fr)

        #align(start)[
          #set par(first-line-indent: 0cm)
          Aprovad#get_gender_ending(gender: type_of_work.gender) em
          #approval_date.day
          de #approval_date.month
          de #approval_date.year
        ]

        #v(0.25fr)

        // Examination committee
        #[
          #set text(weight: "bold")
          #let content = [Banca examinadora]

          #let should_use_larger_text_instead_of_uppercase_to_highlight = should_use_larger_text_instead_of_uppercase_to_highlight_state.get()

          #if should_use_larger_text_instead_of_uppercase_to_highlight {
            set par(
              leading: leading_for_larger_text,
              spacing: spacing_for_larger_text,
            )
            text(
              size: font_size_for_larger_text,
              content,
            )
          } else {
            upper(content)
          }

        ]

        #let is_first_advisor = true
        #for advisor in advisors {
          print_examiner(examiner: advisor, role: get_advisor_role(
            gender: advisor.gender,
            is_co_advisor: not is_first_advisor,
          ))
          is_first_advisor = false
        }
        #for examiner in examination_committee {
          print_examiner(
            examiner: examiner,
            role: none,
          )
        }
      ]

      #if not should_consider_only_odd_pages.get() {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

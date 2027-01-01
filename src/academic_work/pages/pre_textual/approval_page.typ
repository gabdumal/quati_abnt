// # Approval page. Folha de aprovação.
// NBR 14724:2024 §4.2.1.3 and §5.2.4.

#import "../../../common/components/gender.typ": ending_for_gender
#import "../../../common/components/title.typ": print_title
#import "../../../common/style.typ": (
  font_size_of_smaller_text, line_leading_of_simple_text, paragraph_spacing_of_simple_text,
)
#import "../../components/advisors.typ": role_of_advisor, validate_advisor
#import "../../components/examiner.typ": print_examiner
#import "../../components/nature.typ": print_nature
#import "../../components/page.typ": suppress_page_number_for_page
#import "../../components/people.typ": print_people
#import "../../../common/components/document_metadata.typ": validate_metadata
#import "../../../common/components/validation.typ": (
  require_array, require_boolean, require_content, require_dictionary, require_dictionary_fields, require_font_family,
  require_one_of, require_optional_content, require_optional_one_of,
)

#let include_page_for_approval(
  metadata,
  font_family_of_highlighted_text: none,
  font_scale_of_heading_text: 1,
  print_on_both_sides: false,
) = context {
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_one_of(font_scale_of_heading_text, "font_scale_of_heading_text", (1, 1.083333))
  require_boolean(print_on_both_sides, "print_on_both_sides")
  let paragraph_spacing_of_body = par.spacing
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
  let examination_committee = metadata.examination_committee
  let publication_address = metadata.address
  let publication_year = metadata.year
  let custom_nature = metadata.custom_nature
  let approval_date = metadata.approval_date

  require_array(authors, "metadata.authors", allow_empty: false)
  require_dictionary_fields(organization, "metadata.organization", ("name",), allowed_fields: ("name", "gender"))
  require_content(organization.name, "metadata.organization.name")
  if custom_nature == none {
    require_one_of(organization.at("gender", default: none), "metadata.organization.gender", ("m", "f"))
  } else if "gender" in organization {
    require_optional_one_of(organization.gender, "metadata.organization.gender", ("m", "f"))
  }
  require_dictionary_fields(type_of_work, "metadata.type_of_work", ("gender",), allowed_fields: ("name", "gender"))
  require_one_of(type_of_work.gender, "metadata.type_of_work.gender", ("m", "f"))
  if "name" in type_of_work { require_optional_content(type_of_work.name, "metadata.type_of_work.name") }
  require_array(advisors, "metadata.advisors", allow_empty: false)
  for advisor_index in range(advisors.len()) {
    validate_advisor(advisors.at(advisor_index), validation_path: "metadata.advisors[" + str(advisor_index) + "]")
  }
  require_array(examination_committee, "metadata.examination_committee")
  require_content(publication_address, "metadata.address")
  require_content(publication_year, "metadata.year")
  require_dictionary_fields(
    approval_date,
    "metadata.approval_date",
    ("day", "month", "year"),
    allowed_fields: ("day", "month", "year"),
  )
  for date_field_name in ("day", "month", "year") {
    require_content(approval_date.at(date_field_name, default: none), "metadata.approval_date." + date_field_name)
  }
  if volume_number != none { require_content(volume_number, "metadata.volume_number") }
  if area_of_concentration != none { require_content(area_of_concentration, "metadata.area_of_concentration") }
  if custom_nature != none { require_content(custom_nature, "metadata.custom_nature") }
  if program != none {
    require_dictionary_fields(program, "metadata.program", ("name", "gender"), allowed_fields: ("name", "gender"))
    require_content(program.name, "metadata.program.name")
    require_one_of(program.gender, "metadata.program.gender", ("m", "f"))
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
    require_dictionary_fields(degree, "metadata.degree", ("name", "title"), allowed_fields: ("name", "title"))
    require_content(topic, "metadata.degree_topic")
  }

  suppress_page_number_for_page(
    [
      #page()[
        // The approval page has no title or section numbering.
        #set align(center)
        #set text(
          font: font_family_of_highlighted_text,
        )

        // Authors.
        #text(weight: "bold")[
          #print_people(authors)
        ]

        #v(0.25fr)

        // Title.
        #print_title(
          metadata_of_title: metadata.main_language,
          metadata_of_main_language: metadata.main_language,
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
              size: font_size_of_smaller_text,
            )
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

        #v(0.25fr)

        #align(start)[
          #set par(first-line-indent: 0cm)
          Aprovad#ending_for_gender(type_of_work.gender) em
          #approval_date.day
          de #approval_date.month
          de #approval_date.year
        ]

        #v(0.25fr)

        // Examination committee.
        #set par(spacing: paragraph_spacing_of_body)
        #let examination_committee_heading = [Banca examinadora]

        #if font_scale_of_heading_text > 1 {
          text(
            size: font_scale_of_heading_text * 1em,
            weight: "bold",
            examination_committee_heading,
          )
        } else {
          text(
            weight: "bold",
            upper(examination_committee_heading),
          )
        }

        #for advisor_record in advisors {
          print_examiner(
            advisor_record,
            role: role_of_advisor(
              gender: advisor_record.gender,
              is_co_advisor: advisor_record.is_co_advisor,
            ),
          )
        }
        #for examiner_record in examination_committee {
          print_examiner(
            examiner_record,
            role: none,
          )
        }
      ]

      #if print_on_both_sides {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

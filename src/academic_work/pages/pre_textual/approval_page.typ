// # Approval page. Folha de aprovação.
// NBR 14724:2024 §4.2.1.3 and §5.2.4.

#import "../../../common/components/gender.typ": ending_for_gender
#import "../../../common/components/title.typ": print_title
#import "../../../common/style.typ": font_size_of_smaller_text, line_leading_of_smaller_text
#import "../../components/advisors.typ": role_of_advisor
#import "../../components/examiner.typ": print_examiner
#import "../../components/nature.typ": print_nature
#import "../../components/page.typ": suppress_page_number_for_page
#import "../../components/people.typ": print_people
#import "../../../common/components/document_metadata.typ": validate_metadata
#import "../../../common/components/validation.typ": (
  require_array, require_boolean, require_content, require_dictionary, require_dictionary_fields, require_font_family,
  require_non_negative_length, require_one_of, require_optional_content, require_optional_one_of, require_text_size,
)

#let include_page_for_approval(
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
  examination_committee: none,
  publication_address: none,
  publication_year: none,
  custom_nature: none,
  approval_date: none,
  font_family_of_highlighted_text: none,
  heading_emphasis: "uppercase",
  font_size_of_larger_text: none,
  line_leading_of_larger_text: none,
  paragraph_spacing_of_larger_text: none,
  paragraph_spacing_of_body: none,
  print_on_both_sides: false,
) = context {
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_one_of(heading_emphasis, "heading_emphasis", ("uppercase", "larger"))
  require_text_size(font_size_of_larger_text, "font_size_of_larger_text")
  require_non_negative_length(line_leading_of_larger_text, "line_leading_of_larger_text")
  require_non_negative_length(paragraph_spacing_of_larger_text, "paragraph_spacing_of_larger_text")
  require_non_negative_length(paragraph_spacing_of_body, "paragraph_spacing_of_body")
  require_boolean(print_on_both_sides, "print_on_both_sides")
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
  require_dictionary_fields(type_of_work, "type_of_work", ("gender",), allowed_fields: ("name", "gender"))
  require_one_of(type_of_work.gender, "type_of_work.gender", ("m", "f"))
  if "name" in type_of_work { require_optional_content(type_of_work.name, "type_of_work.name") }
  require_array(advisors, "advisors", allow_empty: false)
  require_array(examination_committee, "examination_committee")
  require_content(publication_address, "publication_address")
  require_content(publication_year, "publication_year")
  require_dictionary_fields(
    approval_date,
    "approval_date",
    ("day", "month", "year"),
    allowed_fields: ("day", "month", "year"),
  )
  for date_field_name in ("day", "month", "year") {
    require_content(approval_date.at(date_field_name, default: none), "approval_date." + date_field_name)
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
  if topic != none { require_content(topic, "topic") }
  if custom_nature == none {
    require_dictionary_fields(program, "program", ("name", "gender"), allowed_fields: ("name", "gender"))
    require_dictionary_fields(degree, "degree", ("name", "title"), allowed_fields: ("name", "title"))
    require_content(topic, "topic")
  }

  suppress_page_number_for_page(
    [
      #page()[
        // The approval page has no title or section numbering.
        #set align(center)
        #set par(spacing: 0pt)
        #set text(
          font: font_family_of_highlighted_text,
        )

        // Authors.
        #strong[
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
              leading: line_leading_of_smaller_text,
              spacing: 0pt,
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
        #[
          #set text(weight: "bold")
          #let examination_committee_heading = [Banca examinadora]

          #if heading_emphasis == "larger" {
            set par(
              leading: line_leading_of_larger_text,
              spacing: paragraph_spacing_of_larger_text,
            )
            text(
              size: font_size_of_larger_text,
              examination_committee_heading,
            )
          } else {
            upper(examination_committee_heading)
          }

        ]

        #let advisor_is_first_in_committee = true
        #for advisor_record in advisors {
          print_examiner(
            advisor_record,
            role: role_of_advisor(
              gender: advisor_record.gender,
              co_advisor: not advisor_is_first_in_committee,
            ),
            paragraph_spacing: paragraph_spacing_of_body,
          )
          advisor_is_first_in_committee = false
        }
        #for examiner_record in examination_committee {
          print_examiner(
            examiner_record,
            role: none,
            paragraph_spacing: paragraph_spacing_of_body,
          )
        }
      ]

      #if print_on_both_sides {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

// # Opening. Abertura.

#import "../../common/components/title.typ": content_for_title, print_title
#import "../../common/components/heading.typ": format_primary_heading_text, register_pdf_bookmark
#import "../../common/components/document_metadata.typ": validate_metadata
#import "../../common/components/validation.typ": require_array, require_dictionary, require_font_family, require_one_of
#import "people.typ": print_people
#import "../../common/style.typ": spacing_equal_to_empty_line

#let include_opening(
  metadata,
  font_family_of_highlighted_text: none,
  font_scale_of_heading_text: 1,
) = context {
  require_dictionary(metadata, "metadata")
  validate_metadata(metadata, profile: "article")
  let authors = metadata.authors
  require_array(authors, "metadata.authors", allow_empty: false)
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_one_of(font_scale_of_heading_text, "font_scale_of_heading_text", (1, 1.083333))

  set text(font: font_family_of_highlighted_text)
  set par(first-line-indent: 0pt, spacing: spacing_equal_to_empty_line)

  // NBR 6022:2018 §§5.1.1–5.1.2 cover title differentiation and author placement.
  // Quati styles the ordinary-text title like a level-one heading and uses a 1em gap before the authors.
  block(
    above: auto,
    below: auto,
    width: 100%,
  )[
    #align(center)[
      #register_pdf_bookmark(
        content_for_title(metadata_of_title: metadata.main_language),
      )
      #format_primary_heading_text(
        print_title(
          metadata_of_title: metadata.main_language,
          metadata_of_main_language: metadata.main_language,
        ),
        font_scale_of_heading_text: font_scale_of_heading_text,
      )
      #parbreak()
      #for foreign_language in metadata.foreign_languages [
        #format_primary_heading_text(
          print_title(
            metadata_of_title: foreign_language,
            metadata_of_main_language: metadata.main_language,
          ),
          font_scale_of_heading_text: font_scale_of_heading_text,
        )
        #parbreak()
      ]
    ]
  ]

  align(right)[
    #print_people(
      authors,
      font_family_of_highlighted_text: font_family_of_highlighted_text,
    )
  ]
  parbreak()
}

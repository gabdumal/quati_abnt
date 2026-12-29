// # Opening. Abertura.

#import "../../common/components/font_family.typ": font_family_of_highlighted_text_state
#import "../../common/components/title.typ": content_for_title, print_title
#import "../../common/components/heading.typ": register_pdf_bookmark_for_document
#import "../../common/style.typ": (
  factor_of_one_and_a_half_line_spacing, factor_of_single_line_spacing, font_scale_of_larger_text,
  line_leading_of_article_text, paragraph_spacing_of_article_text,
)
#import "../../common/template.typ": state_for_highlight_heading_with_larger_text
#import "people.typ": print_people_for_article
#import "../../common/components/document_metadata.typ": validate_metadata_for_document
#import "../../common/components/validation.typ": require_array, require_dictionary

#let include_opening_for_article(
  authors: none,
  metadata: none,
) = context {
  require_array(authors, "authors", allow_empty: false)
  require_dictionary(metadata, "metadata")
  validate_metadata_for_document(metadata: metadata, profile: "article")

  set text(
    font: font_family_of_highlighted_text_state.get(),
  )
  set par(
    first-line-indent: 0cm,
    leading: line_leading_of_article_text,
    spacing: paragraph_spacing_of_article_text,
  )

  let font_size_of_article_body = text.size
  let font_size_of_article_title = font_size_of_article_body
  let should_enlarge_article_title = state_for_highlight_heading_with_larger_text.get()
  if should_enlarge_article_title {
    font_size_of_article_title = font_size_of_article_body * font_scale_of_larger_text
  }

  block(
    below: font_size_of_article_body * factor_of_one_and_a_half_line_spacing,
    width: 100%,
  )[
    #align(center)[
      #set text(size: font_size_of_article_title)
      #set par(
        leading: font_size_of_article_title * factor_of_single_line_spacing,
        spacing: font_size_of_article_title * factor_of_single_line_spacing,
      )

      #register_pdf_bookmark_for_document(
        content_for_title(metadata_of_title: metadata.main_language),
      )
      #print_title(
        metadata_of_title: metadata.main_language,
        metadata_of_main_language: metadata.main_language,
      )
      #parbreak()

      #for foreign_language in metadata.foreign_languages [
        #print_title(
          metadata_of_title: foreign_language,
          metadata_of_main_language: metadata.main_language,
        )
        #parbreak()
      ]

    ]
  ]

  align(right)[
    #print_people_for_article(people: authors)
  ]
  parbreak()

  // Author curriculum annotations use asterisks; article-body explanatory notes start at 1.
  counter(footnote).update(0)
}

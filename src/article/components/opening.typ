// # Opening. Abertura.

#import "../../common/components/font_family.typ": font_family_of_highlighted_text_state
#import "../../common/components/title.typ": content_for_title, print_title
#import "../../common/components/heading.typ": register_pdf_bookmark
#import "../../common/style.typ": (
  font_scale_of_larger_text, line_leading_of_article_text, paragraph_spacing_of_article_text,
)
#import "../../common/template.typ": state_for_highlight_heading_with_larger_text
#import "people.typ": print_people
#import "../../common/components/document_metadata.typ": validate_metadata
#import "../../common/components/validation.typ": require_array, require_dictionary


#let include_opening(
  authors: none,
  metadata: none,
) = context {
  require_array(authors, "authors", allow_empty: false)
  require_dictionary(metadata, "metadata")
  validate_metadata(metadata: metadata, profile: "article")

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
  let scale_of_article_title = font_size_of_article_title / font_size_of_article_body

  // NBR 6022:2018 §6.1: the title-to-author transition follows the article's simple spacing.
  block(
    below: auto,
    width: 100%,
  )[
    #align(center)[
      #set text(
        size: font_size_of_article_title,
      )
      #set par(
        leading: scale_of_article_title * line_leading_of_article_text,
        spacing: scale_of_article_title * paragraph_spacing_of_article_text,
      )

      #register_pdf_bookmark(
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
    #print_people(
      people: authors,
    )
  ]
  parbreak()

  // Author curriculum annotations use asterisks; article-body explanatory notes start at 1.
  counter(footnote).update(0)
}

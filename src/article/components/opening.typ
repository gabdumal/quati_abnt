// # Opening. Abertura.

#import "../../common/components/title.typ": content_for_title, print_title
#import "../../common/components/heading.typ": register_pdf_bookmark
#import "../../common/components/document_metadata.typ": validate_metadata
#import "../../common/components/validation.typ": (
  require_array, require_dictionary, require_font_family, require_non_negative_length, require_one_of,
  require_positive_number,
)
#import "people.typ": print_people

#let include_opening(
  authors: none,
  metadata: none,
  font_family_of_common_text: none,
  font_family_of_highlighted_text: none,
  line_leading_of_body: none,
  paragraph_spacing_of_body: none,
  heading_emphasis: "uppercase",
  heading_font_scale: 1.083333,
) = context {
  require_array(authors, "authors", allow_empty: false)
  require_dictionary(metadata, "metadata")
  validate_metadata(metadata, profile: "article")
  require_font_family(font_family_of_common_text, "font_family_of_common_text")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_non_negative_length(line_leading_of_body, "line_leading_of_body")
  require_non_negative_length(paragraph_spacing_of_body, "paragraph_spacing_of_body")
  require_one_of(heading_emphasis, "heading_emphasis", ("uppercase", "larger"))
  require_positive_number(heading_font_scale, "heading_font_scale")

  set text(font: font_family_of_highlighted_text)
  set par(
    first-line-indent: 0cm,
    leading: line_leading_of_body,
    spacing: paragraph_spacing_of_body,
  )

  let font_size_of_article_body = text.size
  let font_size_of_article_title = font_size_of_article_body
  if heading_emphasis == "larger" {
    font_size_of_article_title = font_size_of_article_body * heading_font_scale
  }
  let scale_of_article_title = font_size_of_article_title / font_size_of_article_body

  // NBR 6022:2018 §6.1: the title-to-author transition follows the article's simple spacing.
  block(below: auto, width: 100%)[
    #align(center)[
      #set text(size: font_size_of_article_title)
      #set par(
        leading: scale_of_article_title * line_leading_of_body,
        spacing: scale_of_article_title * paragraph_spacing_of_body,
      )
      #register_pdf_bookmark(content_for_title(metadata_of_title: metadata.main_language))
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
      authors,
      font_family_of_common_text: font_family_of_common_text,
    )
  ]
  parbreak()

  // Author curriculum annotations use asterisks; article-body explanatory notes start at 1.
  counter(footnote).update(0)
}

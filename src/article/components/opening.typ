// # Opening. Abertura.

#import "../../common/components/font_family.typ": font_family_for_highlighted_text_state
#import "../../common/components/title.typ": get_title_content, print_title
#import "../../common/style.typ": leading_of_one, scale_for_larger_text, spacing_of_one_and_a_half
#import "../../common/template.typ": should_use_larger_text_instead_of_uppercase_to_highlight_state
#import "people.typ": print_people
#import "../../common/components/document_metadata.typ": validate_document_metadata
#import "../../common/components/validation.typ": require_array, require_dictionary

#let include_opening(
  authors: none,
  document_metadata: none,
) = context {
  require_array(authors, "authors", allow_empty: false)
  require_dictionary(document_metadata, "document_metadata")
  validate_document_metadata(document_metadata: document_metadata, profile: "article")

  set text(
    font: font_family_for_highlighted_text_state.get(),
  )
  set par(
    first-line-indent: 0cm,
    spacing: 0pt,
  )

  let common_text_size = text.size
  let title_size = common_text_size
  let should_use_larger_text_instead_of_uppercase_to_highlight = should_use_larger_text_instead_of_uppercase_to_highlight_state.get()
  if should_use_larger_text_instead_of_uppercase_to_highlight {
    title_size = common_text_size * scale_for_larger_text
  }

  block(
    below: common_text_size * spacing_of_one_and_a_half,
    width: 100%,
  )[
    #align(center)[
      #set text(size: title_size)
      #set par(
        leading: title_size * leading_of_one,
        spacing: 0pt,
      )

      #hide[#heading(numbering: none, outlined: false, bookmarked: true)[#get_title_content(
        title_language_metadata: document_metadata.main_language,
      )]]
      #print_title(
        title_language_metadata: document_metadata.main_language,
        main_language: document_metadata.main_language,
      )
      #parbreak()

      #for foreign_language in document_metadata.foreign_languages [
        #print_title(
          title_language_metadata: foreign_language,
          main_language: document_metadata.main_language,
        )
        #parbreak()
      ]

    ]
  ]

  align(right)[
    #print_people(people: authors)
  ]
  parbreak()

  // Author curriculum annotations use asterisks; article-body explanatory notes start at 1.
  counter(footnote).update(0)
}

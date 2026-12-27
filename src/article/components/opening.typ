// # Opening. Abertura.
// NBR 6022:2018 5.1.

#import "../../common/components/font_family.typ": font_family_for_highlighted_text_state
#import "../../common/components/title.typ": print_title_entry
#import "../../common/style.typ": (
  font_size_for_common_text, font_size_for_larger_text, leading_for_common_text, leading_for_larger_text,
  spacing_for_common_text, spacing_for_larger_text,
)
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
  )

  align(center)[
    #let should_use_larger_text_instead_of_uppercase_to_highlight = should_use_larger_text_instead_of_uppercase_to_highlight_state.get()

    #let size = font_size_for_common_text
    #let leading = leading_for_common_text
    #let spacing = spacing_for_common_text

    #if should_use_larger_text_instead_of_uppercase_to_highlight {
      size = font_size_for_larger_text
      leading = leading_for_larger_text
      spacing = spacing_for_larger_text
    }

    #set text(size: size)
    #set par(leading: leading, spacing: spacing)

    // The semantic title is configured once by the shared template. This is
    // its only visible native title element in an article.
    #text(weight: "bold")[#title()]
    #parbreak()

    // Translated titles are visual title copies, not additional document titles.
    #for translated_title in document_metadata.translated_titles [
      #print_title_entry(title_entry: translated_title)
      #parbreak()
    ]

    #v(spacing_for_common_text)
  ]

  align(right)[
    #print_people(people: authors)
  ]
  parbreak()

  counter(footnote).update(0)
}

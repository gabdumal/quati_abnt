// # Foreign text. Texto estrangeiro.

#import "document_metadata.typ": apply_language_to_content

#let format_text_for_foreign_language = (
  it,
  language_tag: "en-US",
) => emph(
  apply_language_to_content(
    it,
    language_tag: language_tag,
  ),
)

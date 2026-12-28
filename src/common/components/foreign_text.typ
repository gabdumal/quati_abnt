// # Foreign text. Texto estrangeiro.

#import "document_metadata.typ": with_language

#let foreign_text = (
  it,
  language_tag: "en-US",
) => emph(
  with_language(
    language_tag: language_tag,
    body: it,
  ),
)

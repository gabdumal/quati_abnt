// # Text in a foreign language. Texto em língua estrangeira.

#import "document_metadata.typ": parse_language_tag
#import "validation.typ": require_content, require_string

// Foreign passages are emphasized and tagged with their own language.
// The content block is the positional argument; the optional language tag
// defaults to American English for standalone foreign passages.
#let foreign_text = (
  it,
  language_tag: "en-US",
) => {
  require_string(language_tag, "language_tag")
  require_content(it, "body")

  let language = parse_language_tag(language_tag: language_tag)

  emph(
    text(
      lang: language.lang,
      script: language.script,
      region: language.region,
      it,
    ),
  )
}

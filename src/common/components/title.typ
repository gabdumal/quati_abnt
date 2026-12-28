// # Title. Título do trabalho.

#import "document_metadata.typ": parse_language_tag, with_language
#import "foreign_text.typ": foreign_text
#import "validation.typ": require_boolean, require_content, require_dictionary_fields

// Build the shared title body once so main- and foreign-language titles keep
// identical title/subtitle layout and punctuation.
#let get_title_body(title_language_metadata: none) = {
  require_dictionary_fields(
    title_language_metadata,
    "title_language_metadata",
    ("language", "document_title", "abstract"),
    allowed_fields: ("language", "document_title", "abstract"),
  )
  require_dictionary_fields(
    title_language_metadata.document_title,
    "title_language_metadata.document_title",
    ("text", "subtitle"),
    allowed_fields: ("text", "subtitle"),
  )
  require_content(title_language_metadata.document_title.text, "title_language_metadata.document_title.text")
  if title_language_metadata.document_title.subtitle != none {
    require_content(
      title_language_metadata.document_title.subtitle,
      "title_language_metadata.document_title.subtitle",
    )
  }

  [#title_language_metadata.document_title.text#if (
      title_language_metadata.document_title.subtitle != none
    ) [: #title_language_metadata.document_title.subtitle]]
}

// Return language-tagged title content for Typst's semantic document metadata.
#let get_title_content(title_language_metadata: none) = {
  let title_body = get_title_body(title_language_metadata: title_language_metadata)
  with_language(
    language_tag: title_language_metadata.language,
    body: title_body,
  )
}

// Render any title bundle using the document's main language as the reference.
// Foreign-language titles receive the same layout plus foreign_text treatment.
#let print_title(
  title_language_metadata: none,
  main_language: none,
  with_weight: true,
) = {
  require_dictionary_fields(
    main_language,
    "main_language",
    ("language", "document_title", "abstract"),
    allowed_fields: ("language", "document_title", "abstract"),
  )
  require_boolean(with_weight, "with_weight")

  let title_body = get_title_body(title_language_metadata: title_language_metadata)
  let title_language = parse_language_tag(language_tag: title_language_metadata.language)
  let document_main_language = parse_language_tag(language_tag: main_language.language)

  set text(weight: if with_weight { "bold" } else { "regular" })

  if title_language.canonical == document_main_language.canonical {
    with_language(
      language_tag: title_language_metadata.language,
      body: title_body,
    )
  } else {
    foreign_text(
      title_body,
      language_tag: title_language_metadata.language,
    )
  }
}

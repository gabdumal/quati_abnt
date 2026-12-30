// # Title. Título do trabalho.

#import "document_metadata.typ": apply_language_to_content, metadata_for_language_tag
#import "foreign_text.typ": format_text_for_foreign_language
#import "validation.typ": require_boolean, require_content, require_dictionary_fields

#let content_of_title_metadata(metadata_of_title: none) = {
  require_dictionary_fields(
    metadata_of_title,
    "metadata_of_title",
    ("language", "document_title", "abstract"),
    allowed_fields: ("language", "document_title", "abstract"),
  )
  require_dictionary_fields(
    metadata_of_title.document_title,
    "metadata_of_title.document_title",
    ("text", "subtitle"),
    allowed_fields: ("text", "subtitle"),
  )
  require_content(metadata_of_title.document_title.text, "metadata_of_title.document_title.text")
  if metadata_of_title.document_title.subtitle != none {
    require_content(
      metadata_of_title.document_title.subtitle,
      "metadata_of_title.document_title.subtitle",
    )
  }

  // NBR 14724:2024 §4.1.1(c)–(d): a supplied subtitle follows the title after a colon.
  [#metadata_of_title.document_title.text#if (
      metadata_of_title.document_title.subtitle != none
    ) [: #metadata_of_title.document_title.subtitle]]
}

#let content_for_title(metadata_of_title: none) = {
  let content_of_title = content_of_title_metadata(metadata_of_title: metadata_of_title)
  apply_language_to_content(
    content_of_title,
    language_tag: metadata_of_title.language,
  )
}

#let print_title(
  metadata_of_title: none,
  metadata_of_main_language: none,
  bold: true,
) = {
  require_dictionary_fields(
    metadata_of_main_language,
    "metadata_of_main_language",
    ("language", "document_title", "abstract"),
    allowed_fields: ("language", "document_title", "abstract"),
  )
  require_boolean(bold, "bold")

  let content_of_title = content_of_title_metadata(metadata_of_title: metadata_of_title)
  let metadata_of_title_language_tag = metadata_for_language_tag(language_tag: metadata_of_title.language)
  let metadata_of_main_language_tag = metadata_for_language_tag(language_tag: metadata_of_main_language.language)

  // Project convention: visible document titles are bold by default; ABNT 14724 4.1.1 defines title content/order, not mandatory bold weight.
  set text(weight: if bold { "bold" } else { "regular" })

  if metadata_of_title_language_tag.canonical == metadata_of_main_language_tag.canonical {
    apply_language_to_content(
      content_of_title,
      language_tag: metadata_of_title.language,
    )
  } else {
    format_text_for_foreign_language(
      content_of_title,
      language_tag: metadata_of_title.language,
    )
  }
}

// # Title. Título do trabalho.

#import "document_metadata.typ": with_language
#import "foreign_text.typ": foreign_text
#import "validation.typ": require_boolean, require_content, require_dictionary_fields

// Render a simple title body. `main_title` is intentionally reserved for the
// actual work title; structural-element headings use `element_title`.
#let print_title(
  main_title: none,
  subtitle: none,
  with_weight: true,
) = {
  require_content(main_title, "main_title")
  if subtitle != none { require_content(subtitle, "subtitle") }
  require_boolean(with_weight, "with_weight")

  let weight = if with_weight { "bold" } else { "regular" }
  set text(weight: weight)
  [#main_title#if subtitle != none [: #text(weight: "regular")[#subtitle]]]
}

// A title entry is one language-specific title from document_metadata. Its
// `text` and optional `subtitle` are rendered together under that language.
#let get_title_content(title_entry: none) = {
  require_dictionary_fields(
    title_entry,
    "title_entry",
    ("language", "text", "subtitle"),
    allowed_fields: ("language", "text", "subtitle"),
  )
  require_content(title_entry.text, "title_entry.text")
  if title_entry.subtitle != none { require_content(title_entry.subtitle, "title_entry.subtitle") }

  with_language(
    language_tag: title_entry.language,
    body: [#title_entry.text#if title_entry.subtitle != none [: #title_entry.subtitle]],
  )
}

#let print_title_entry(
  title_entry: none,
  emphasize: true,
  with_weight: true,
) = {
  require_dictionary_fields(
    title_entry,
    "title_entry",
    ("language", "text", "subtitle"),
    allowed_fields: ("language", "text", "subtitle"),
  )
  require_boolean(with_weight, "with_weight")
  require_boolean(emphasize, "emphasize")

  set text(weight: if with_weight { "bold" } else { "regular" })
  if emphasize {
    foreign_text(
      language_tag: title_entry.at("language", default: none),
      get_title_content(title_entry: title_entry),
    )
  } else {
    get_title_content(title_entry: title_entry)
  }
}

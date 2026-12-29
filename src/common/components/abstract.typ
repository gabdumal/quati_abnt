// # Abstract. Resumo.
// NBR 14724:2024 4.2.1.7, NBR 14724:2024 4.2.1.8.

#import "../style.typ": leading_for_common_text
#import "document_metadata.typ": parse_language_tag, with_language
#import "foreign_text.typ": foreign_text
#import "validation.typ": require_array, require_content, require_dictionary_fields, require_string

// Render the abstract from its language bundle. Its body and keyword line are
// automatically tagged and emphasized when its language differs from the
// document's main language. Callers must not wrap these passages manually.
#let include_abstract(
  language_entry: none,
  main_language: none,
  leading: leading_for_common_text,
) = {
  require_dictionary_fields(
    language_entry,
    "language_entry",
    ("language", "document_title", "abstract"),
    allowed_fields: ("language", "document_title", "abstract"),
  )
  require_dictionary_fields(
    language_entry.abstract,
    "language_entry.abstract",
    ("element_title", "body", "keywords_title", "keywords"),
    allowed_fields: ("element_title", "body", "keywords_title", "keywords"),
  )
  require_string(main_language, "main_language")
  let abstract = language_entry.abstract
  require_content(abstract.element_title, "language_entry.abstract.element_title")
  require_content(abstract.body, "language_entry.abstract.body")
  require_content(abstract.keywords_title, "language_entry.abstract.keywords_title")
  require_array(abstract.keywords, "language_entry.abstract.keywords", allow_empty: false)
  for index in range(abstract.keywords.len()) {
    require_content(abstract.keywords.at(index), "language_entry.abstract.keywords[" + str(index) + "]")
  }

  let abstract_language = parse_language_tag(language_tag: language_entry.language)
  let document_language = parse_language_tag(language_tag: main_language)
  let is_foreign = abstract_language.canonical != document_language.canonical

  let abstract_heading = with_language(
    heading(
      numbering: none,
      outlined: false,
    )[#abstract.element_title],
    language_tag: language_entry.language,
  )

  let abstract_content = [
    #abstract.body
    #block(above: leading)[
      #par(first-line-indent: 0pt)[
        #text(weight: "bold")[#abstract.keywords_title:]
        #abstract.keywords.join("; ").
      ]
    ]
  ]

  [
    #abstract_heading
    #if is_foreign {
      foreign_text(
        abstract_content,
        language_tag: language_entry.language,
      )
    } else {
      with_language(
        abstract_content,
        language_tag: language_entry.language,
      )
    }
  ]
}

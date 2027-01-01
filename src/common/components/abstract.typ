// # Abstract. Resumo.
// NBR 14724:2024 §4.2.1.7, §4.2.1.8.

#import "document_metadata.typ": apply_language_to_content, metadata_for_language_tag
#import "foreign_language.typ": foreign_language
#import "validation.typ": require_array, require_content, require_dictionary_fields, require_string
#import "../style.typ": paragraph_spacing_of_simple_text, spacing_equal_to_empty_line

#let include_abstract(
  metadata_of_language: none,
  language_tag_of_main_language: none,
  spacing_to_keywords: spacing_equal_to_empty_line,
) = context {
  require_dictionary_fields(
    metadata_of_language,
    "metadata_of_language",
    ("language", "document_title", "abstract"),
    allowed_fields: ("language", "document_title", "abstract"),
  )
  require_dictionary_fields(
    metadata_of_language.abstract,
    "metadata_of_language.abstract",
    ("element_title", "body", "keywords_title", "keywords"),
    allowed_fields: ("element_title", "body", "keywords_title", "keywords"),
  )
  require_string(language_tag_of_main_language, "language_tag_of_main_language")
  let metadata_of_abstract = metadata_of_language.abstract
  require_content(metadata_of_abstract.element_title, "metadata_of_language.abstract.element_title")
  require_content(metadata_of_abstract.body, "metadata_of_language.abstract.body")
  require_content(metadata_of_abstract.keywords_title, "metadata_of_language.abstract.keywords_title")
  require_array(metadata_of_abstract.keywords, "metadata_of_language.abstract.keywords", allow_empty: false)
  for keyword_index in range(metadata_of_abstract.keywords.len()) {
    require_content(
      metadata_of_abstract.keywords.at(keyword_index),
      "metadata_of_language.abstract.keywords[" + str(keyword_index) + "]",
    )
  }

  let language_metadata_of_abstract = metadata_for_language_tag(metadata_of_language.language)
  let metadata_of_main_language = metadata_for_language_tag(language_tag_of_main_language)
  let language_is_foreign = language_metadata_of_abstract.canonical != metadata_of_main_language.canonical

  let heading_of_abstract = apply_language_to_content(
    heading(
      numbering: none,
      outlined: false,
      metadata_of_abstract.element_title,
    ),
    language_tag: metadata_of_language.language,
  )

  let content_of_abstract_with_keywords = [
    // NBR 6028:2021 §4.1.2: supply the abstract as one concise paragraph, without topic enumeration.
    #metadata_of_abstract.body

    // NBR 6028:2021 §§4.1.2 and 4.1.7: keep the abstract in one paragraph and place keywords below it. The 1em gap is a project convention.
    #par(
      first-line-indent: 0pt,
      spacing: spacing_to_keywords,
    )[
      // Project convention: bold the keyword label; NBR 6028:2021 §4.1.7 prescribes its wording and punctuation, not its weight.
      #text(weight: "bold")[#metadata_of_abstract.keywords_title:]
      // NBR 6028:2021 §4.1.7: separate keywords with semicolons and end with a period; the author supplies lowercase initials except for proper nouns and scientific names.
      #metadata_of_abstract.keywords.join("; ").
    ]
  ]

  [
    #heading_of_abstract
    #if language_is_foreign {
      foreign_language(
        content_of_abstract_with_keywords,
        language_tag: metadata_of_language.language,
      )
    } else {
      apply_language_to_content(
        content_of_abstract_with_keywords,
        language_tag: metadata_of_language.language,
      )
    }
  ]
}

// # Abstract. Resumo.
// NBR 14724:2024 4.2.1.7, 4.2.1.8.

#import "../style.typ": line_leading_of_academic_work_text
#import "document_metadata.typ": metadata_for_language_tag, apply_language_to_content
#import "foreign_text.typ": format_text_for_foreign_language
#import "validation.typ": require_array, require_content, require_dictionary_fields, require_string

#let include_abstract_for_document(
  metadata_of_language: none,
  language_tag_of_main_language: none,
  line_leading_of_abstract: line_leading_of_academic_work_text,
) = {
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
    require_content(metadata_of_abstract.keywords.at(keyword_index), "metadata_of_language.abstract.keywords[" + str(keyword_index) + "]")
  }

  let language_metadata_of_abstract = metadata_for_language_tag(language_tag: metadata_of_language.language)
  let metadata_of_main_language = metadata_for_language_tag(language_tag: language_tag_of_main_language)
  let language_is_foreign = language_metadata_of_abstract.canonical != metadata_of_main_language.canonical

  let heading_of_abstract = apply_language_to_content(
    heading(
      numbering: none,
      outlined: false,
    )[#metadata_of_abstract.element_title],
    language_tag: metadata_of_language.language,
  )

  let content_of_abstract_with_keywords = [
    #metadata_of_abstract.body
    #block(above: line_leading_of_abstract)[
      #par(first-line-indent: 0pt)[
        #text(weight: "bold")[#metadata_of_abstract.keywords_title:]
        #metadata_of_abstract.keywords.join("; ").
      ]
    ]
  ]

  [
    #heading_of_abstract
    #if language_is_foreign {
      format_text_for_foreign_language(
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

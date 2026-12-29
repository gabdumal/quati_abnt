// # Abstract. Resumo.

#import "../../common/components/abstract.typ": include_abstract_for_document
#import "../../common/components/document_metadata.typ": validate_metadata_for_document
#import "../../common/components/validation.typ": require_dictionary_fields
#import "../../common/style.typ": line_leading_of_article_text

#let include_abstracts_for_article(metadata: none) = {
  require_dictionary_fields(metadata, "metadata", ("main_language", "foreign_languages"))
  validate_metadata_for_document(metadata: metadata, profile: "article")

  include_abstract_for_document(
    metadata_of_language: metadata.main_language,
    language_tag_of_main_language: metadata.main_language.language,
    line_leading_of_abstract: line_leading_of_article_text,
  )
  for foreign_language in metadata.foreign_languages {
    include_abstract_for_document(
      metadata_of_language: foreign_language,
      language_tag_of_main_language: metadata.main_language.language,
      line_leading_of_abstract: line_leading_of_article_text,
    )
  }
}

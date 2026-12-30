// # Abstract. Resumo.

#import "../../common/components/abstract.typ": include_abstract
#import "../../common/components/document_metadata.typ": validate_metadata
#import "../../common/components/validation.typ": require_dictionary_fields


#let include_abstracts(metadata: none) = {
  require_dictionary_fields(metadata, "metadata", ("main_language", "foreign_languages"))
  validate_metadata(metadata: metadata, profile: "article")

  include_abstract(
    metadata_of_language: metadata.main_language,
    language_tag_of_main_language: metadata.main_language.language,
  )
  for foreign_language in metadata.foreign_languages {
    include_abstract(
      metadata_of_language: foreign_language,
      language_tag_of_main_language: metadata.main_language.language,
    )
  }
}

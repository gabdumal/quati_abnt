// # Abstract. Resumo.

#import "../../common/components/abstract.typ": include_abstract
#import "../../common/components/document_metadata.typ": validate_document_metadata
#import "../../common/components/validation.typ": require_dictionary_fields
#import "../../common/style.typ": simple_leading_for_common_text

#let include_abstracts(document_metadata: none) = {
  require_dictionary_fields(document_metadata, "document_metadata", ("main_language", "foreign_languages"))
  validate_document_metadata(document_metadata: document_metadata, profile: "article")

  include_abstract(
    language_entry: document_metadata.main_language,
    main_language: document_metadata.main_language.language,
    leading: simple_leading_for_common_text,
  )
  for foreign_language in document_metadata.foreign_languages {
    include_abstract(
      language_entry: foreign_language,
      main_language: document_metadata.main_language.language,
      leading: simple_leading_for_common_text,
    )
  }
}

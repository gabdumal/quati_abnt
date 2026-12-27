// # Abstract. Resumo.

#import "../../common/components/abstract.typ": include_abstract
#import "../../common/components/document_metadata.typ": validate_document_metadata
#import "../../common/components/validation.typ": require_dictionary_fields

#let include_abstracts(document_metadata: none) = {
  require_dictionary_fields(document_metadata, "document_metadata", ("main_title", "abstracts"))
  validate_document_metadata(document_metadata: document_metadata, profile: "article")

  for abstract in document_metadata.abstracts {
    include_abstract(
      abstract: abstract,
      main_language: document_metadata.main_title.language,
    )
  }
}

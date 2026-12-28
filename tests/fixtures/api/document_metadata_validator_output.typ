// # Document Metadata Validator Output. Saída do Validador de Metadados.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let metadata = (
  main_language: (
    language: "en-US",
    document_title: (text: [A test document], subtitle: none),
    abstract: (
      element_title: [ABSTRACT],
      body: [An abstract used to test metadata validation.],
      keywords_title: [Keywords],
      keywords: ("Typst", "validation"),
    ),
  ),
  foreign_languages: (),
)

#quati-abnt.common.components.validate_document_metadata(
  document_metadata: metadata,
  profile: "article",
)

DOCUMENT_METADATA_VALIDATION_OUTPUT
Metadata validation completed.

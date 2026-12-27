// Document metadata validation is assertion-only.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let metadata = (
  main_title: (
    language: "en-US",
    text: [A test document],
    subtitle: none,
  ),
  translated_titles: (),
  abstracts: (
    (
      language: "en-US",
      element_title: [ABSTRACT],
      body: [An abstract used to test metadata validation.],
      keywords_title: [Keywords],
      keywords: ("Typst", "validation"),
    ),
  ),
)

#assert(
  quati-abnt.common.components.validate_document_metadata(
    document_metadata: metadata,
    profile: "article",
  ) == none,
)

The metadata validator must not emit its input dictionary.

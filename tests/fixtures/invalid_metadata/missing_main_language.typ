// This fixture is expected to fail metadata validation because the main-language bundle is missing.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let metadata_of_document = (
  foreign_languages: (),
)

#show: it => quati-abnt.article.template(
  it,
  metadata: metadata_of_document,
  page_numbering_enabled: false,
)

#title()

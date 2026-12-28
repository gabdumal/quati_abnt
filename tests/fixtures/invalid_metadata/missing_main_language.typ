// This fixture is expected to fail metadata validation because the main-language bundle is missing.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let document_metadata = (
  foreign_languages: (),
)

#show: it => quati-abnt.article.template(
  it,
  document_metadata: document_metadata,
  should_number_pages: false,
)

#title()

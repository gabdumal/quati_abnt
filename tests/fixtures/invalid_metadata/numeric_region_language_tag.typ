// This fixture is expected to fail metadata validation.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let document_metadata = (
  main_title: (
    language: "en-419",
    text: [Test title],
    subtitle: none,
  ),
  translated_titles: (),
  abstracts: (
    (
      language: "en-419",
      element_title: [ABSTRACT],
      body: [Test abstract.],
      keywords_title: [Keywords],
      keywords: ("test",),
    ),
  ),
)
#show: it => quati-abnt.article.template(
  it,
  document_metadata: document_metadata,
  should_number_pages: false,
)

#title()

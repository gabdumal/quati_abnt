// # Pre-textual elements. Elementos pré-textuais.

#import "../data/data.typ": authors, metadata_of_document
#import "../components.typ": *
#import "../packages.typ": (
  glossarium, quati-abnt.article.components.include_abstracts_for_article, quati-abnt.article.components.include_opening_for_article,
)


// ## Display. Exibição.

#include_opening_for_article(
  authors: authors,
  metadata: metadata_of_document,
)

#include_abstracts_for_article(metadata: metadata_of_document)

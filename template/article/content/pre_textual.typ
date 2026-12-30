// # Pre-textual elements. Elementos pré-textuais.

#import "../data/data.typ": authors, metadata_of_document
#import "../components.typ": *
#import "../packages.typ": (
  glossarium, quati-abnt.article.components.include_abstracts, quati-abnt.article.components.include_opening,
)


#include_opening(
  authors: authors,
  metadata: metadata_of_document,
)

#include_abstracts(metadata: metadata_of_document)

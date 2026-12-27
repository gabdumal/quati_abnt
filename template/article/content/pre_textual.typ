// # Pre-textual elements. Elementos pré-textuais.
// NBR 6022:2018 5.1

#import "../data/data.typ": authors, document_metadata
#import "../components.typ": *
#import "../packages.typ": (
  glossarium, quati-abnt.article.components.include_abstracts, quati-abnt.article.components.include_opening,
)


// ## Display. Exibição.

#include_opening(
  authors: authors,
  document_metadata: document_metadata,
)

#include_abstracts(document_metadata: document_metadata)

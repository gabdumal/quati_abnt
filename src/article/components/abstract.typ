// # Abstract. Resumo.

#import "../../common/components/abstract.typ": include_abstract

#let include_abstracts(document_metadata) = {
  for abstract in document_metadata.abstracts {
    include_abstract(abstract)
  }
}

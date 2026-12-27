// # Abstracts. Resumos.
// NBR 14724:2024 4.2.1.7, NBR 14724:2024 4.2.1.8.

#import "../data/data.typ": document_metadata
#import "../packages.typ": quati-abnt.academic_work.pages.include_abstract_page

// Abstract order is independent of translated-title order and follows this array.
#for abstract in document_metadata.abstracts {
  include_abstract_page(
    abstract: abstract,
    main_language: document_metadata.main_title.language,
  )
}

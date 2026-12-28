// # Abstracts. Resumos.
// NBR 14724:2024 4.2.1.7, NBR 14724:2024 4.2.1.8.

#import "../data/data.typ": document_metadata
#import "../packages.typ": quati-abnt.academic_work.pages.include_abstract_page

// Render the main-language abstract first, followed by the foreign-language bundles.
#include_abstract_page(
  language_entry: document_metadata.main_language,
  main_language: document_metadata.main_language.language,
)
#for foreign_language in document_metadata.foreign_languages {
  include_abstract_page(
    language_entry: foreign_language,
    main_language: document_metadata.main_language.language,
  )
}

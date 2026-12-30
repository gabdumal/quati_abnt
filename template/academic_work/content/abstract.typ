// # Abstracts. Resumos.
// NBR 14724:2024 §4.2.1.7, NBR 14724:2024 §4.2.1.8.

#import "../data/data.typ": metadata_of_document
#import "../packages.typ": quati-abnt.academic_work.pages.include_page_for_abstract

// Render the main-language abstract first, followed by the foreign-language bundles.
#include_page_for_abstract(
  metadata_of_language: metadata_of_document.main_language,
  language_tag_of_main_language: metadata_of_document.main_language.language,
)
#for foreign_language in metadata_of_document.foreign_languages {
  include_page_for_abstract(
    metadata_of_language: foreign_language,
    language_tag_of_main_language: metadata_of_document.main_language.language,
  )
}

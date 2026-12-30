// # External elements. Elementos externos.
// NBR 14724:2024 §4.1.

#import "../data/data.typ": address, authors, metadata_of_document, institution, organization, program, volume_number, year
#import "../packages.typ": quati-abnt.academic_work.pages.include_page_for_cover


// ## Cover. Capa.
// NBR 14724:2024 §4.1.1.

#include_page_for_cover(
  publication_address: address,
  authors: authors,
  institution: institution,
  organization: organization,
  program: program,
  metadata: metadata_of_document,
  volume_number: volume_number,
  publication_year: year,
)

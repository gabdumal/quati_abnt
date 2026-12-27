// # External elements. Elementos externos.
// NBR 14724:2024 4.1

#import "../data/data.typ": address, authors, document_metadata, institution, organization, program, volume_number, year
#import "../packages.typ": quati-abnt.academic_work.pages.include_cover


// ## Cover. Capa.
// NBR 14724:2024 4.1.1

#include_cover(
  address: address,
  authors: authors,
  institution: institution,
  organization: organization,
  program: program,
  document_metadata: document_metadata,
  volume_number: volume_number,
  year: year,
)

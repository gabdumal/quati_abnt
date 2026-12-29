// # Post-textual elements. Elementos pós-textuais.
// NBR 14724:2024 4.2.3

#import "../components.typ": *
#import "../data/glossary.typ": glossary_entries
#import "../packages.typ": (
  quati-abnt.academic_work.pages.include_page_for_glossary, quati-abnt.common.components.include_annex_for_document,
  quati-abnt.common.components.include_appendix_for_document,
)


// ====================
// ## Glossary. Glossário.
// NBR 14724:2024 4.2.3.2

#include_page_for_glossary(
  disable_back_references: true,
  entries: glossary_entries,
)

// ====================


// ====================
// ## Appendixes. Apêndices.
// NBR 14724:2024 4.2.3.3

#counter(heading).update(0)

#include_appendix_for_document(
  title: [lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magnam aliquam quaerat],
  label: <apêndice:lorem>,
)[
  #lorem(50)
]

// ====================

// ====================
// ## Annexes. Anexos.
// NBR 14724:2024 4.2.3.4

#counter(heading).update(0)

#include_annex_for_document(
  title: [Quod idem licet transferre in voluptatem, ut],
  label: <anexo:quod>,
)[
  #lorem(50)
]

// ====================

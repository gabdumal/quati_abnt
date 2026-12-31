// # Post-textual elements. Elementos pós-textuais.
// NBR 14724:2024 §4.2.3.

#import "../packages.typ": *
#import "../components.typ": *
#import "../data/glossary.typ": glossary_entries


// ## Glossary. Glossário.
// NBR 14724:2024 §4.2.3.2.

#include_page_for_glossary(
  disable_back_references: true,
  glossary_entries,
)


// ## Appendixes. Apêndices.
// NBR 14724:2024 §4.2.3.3.

#include_appendix(
  title: [lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magnam aliquam quaerat],
  label: <apêndice:lorem>,
)[
  #lorem(50)
]


// ## Annexes. Anexos.
// NBR 14724:2024 §4.2.3.4.

#include_annex(
  title: [Quod idem licet transferre],
  label: <anexo:quod>,
)[
  #lorem(50)
]

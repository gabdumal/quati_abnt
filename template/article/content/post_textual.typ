// # Post-textual elements. Elementos pós-textuais.

#import "../components.typ": *
#import "../data/glossary.typ": glossaries_entries
#import "../packages.typ": (
  quati-abnt.article.components.include_acknowledgements, quati-abnt.common.components.include_annex,
  quati-abnt.common.components.include_appendix, quati-abnt.common.components.include_glossary,
)


// ====================
// ## Glossary. Glossário.

#include_glossary(
  disable_back_references: true,
  entries: glossaries_entries,
)

// ====================

// ====================
// ## Appendixes. Apêndices.

#counter(heading).update(0)

#include_appendix(
  element_title: [Quod idem licet transferre in voluptatem, ut],
  label: <apêndice:quod>,
)[
  #lorem(50)
]

// ====================

// ====================
// ## Annexes. Anexos.

#counter(heading).update(0)

#include_annex(
  element_title: [Quod idem licet transferre in voluptatem, ut],
  label: <anexo:quod>,
)[
  #lorem(50)
]

// ====================

// ====================
// ## Acknowledgments. Agradecimentos.

#include_acknowledgements[
  Agradecemos ao Grupo de Educação Tutorial em Sistemas de Informação (GetSi) da Universidade Federal de Juiz de Fora (UFJF) por prover bolsas de apoio na graduação que possibilitaram a realização deste trabalho.
]

// ====================

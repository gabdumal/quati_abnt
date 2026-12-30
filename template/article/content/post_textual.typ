// # Post-textual elements. Elementos pós-textuais.

#import "../components.typ": *
#import "../data/glossary.typ": all_glossary_entries
#import "../packages.typ": (
  quati-abnt.article.components.include_acknowledgements, quati-abnt.common.components.include_glossary,
  quati-abnt.supplementary_material.include_annex, quati-abnt.supplementary_material.include_appendix,
)


// ## Glossary. Glossário.

#include_glossary(
  disable_back_references: true,
  entries: all_glossary_entries,
)


// ## Appendixes. Apêndices.

#include_appendix(
  title: [Quod idem licet transferre in voluptatem, ut],
  label: <apêndice:quod>,
)[
  #lorem(50)
]


// ## Annexes. Anexos.

#include_annex(
  title: [Quod idem licet transferre in voluptatem, ut],
  label: <anexo:quod>,
)[
  #lorem(50)
]


// ## Acknowledgments. Agradecimentos.

#include_acknowledgements[
  Agradecemos ao Grupo de Educação Tutorial em Sistemas de Informação (GetSi) da Universidade Federal de Juiz de Fora (UFJF) por prover bolsas de apoio na graduação que possibilitaram a realização deste trabalho.
]

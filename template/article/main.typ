// # Article. Artigo.

#import "components.typ": *
#import "data/data.typ": metadata_of_document
#import "data/glossary.typ": all_glossary_entries
#import "packages.typ": *


// ## Glossary. Glossário.
#show: glossarium.make-glossary
#let entries_for_glossarium = quati-abnt.common.components.prepare_entries_for_glossary(
  entries: all_glossary_entries,
  validation_path: "all_glossary_entries",
)
#glossarium.register-glossary(entries_for_glossarium)


// ## Template. Modelo.
#show: quati-abnt.links.configure(
  color: quati-abnt.links.style.color_of_hyperlinks,
)
#show: quati-abnt.footnotes.configure()
#show: apply_bibliography_to_document
#show: it => quati-abnt.article.template(
  it,
  metadata: metadata_of_document,

  // Define the font size for common text.
  // Defina o tamanho de fonte para o texto comum.
  base_font_size: quati-abnt.common.style.font_size_of_document_by_default,

  // Define the font family to be used on each context.
  // Defina a família tipográfica a ser utilizada em cada contexto.
  font_family_of_common_text: quati-abnt.common.style.font_family_of_serif_text,
  font_family_of_highlighted_text: quati-abnt.common.style.font_family_of_sans_serif_text,
  font_family_of_math_text: quati-abnt.common.style.font_family_of_math_equations,
  font_family_of_monospaced_text: quati-abnt.common.style.font_family_of_monospaced_text,

  // Define whether to use larger text as typographic highlight instead of uppercase.
  // Defina se deve ser utilizada uma fonte maior como destaque tipográfico em vez de caixa-alta.
  highlight_heading_with_larger_text: false,

  // Define whether to count pages and place its numbers at the headers.
  // Defina se deve contar as páginas e exibir seus números nos cabeçalhos.
  page_numbering_enabled: true,
)


// ## Content. Conteúdo.

// ### Pre-textual elements. Elementos pré-textuais.
#include "content/pre_textual.typ"

// ### Textual elements. Elementos textuais.
#include "content/textual/main.typ"

// ### Bibliography. Referências.
#bibliography("data/bibliography.bib")

// ### Post-textual elements. Elementos pós-textuais.
#include "content/post_textual.typ"

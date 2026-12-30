// # Academic Work. Trabalho Acadêmico.
// NBR 14724:2024.

#import "components.typ": *
#import "data/data.typ": metadata_of_document
#import "data/glossary.typ": abbreviation_entries, glossary_entries, symbol_entries
#import "packages.typ": *


// ## Glossary. Glossário.
#show: glossarium.make-glossary
#let abbreviation_entries_for_glossarium = quati-abnt.common.components.prepare_entries_for_glossary(
  entries: abbreviation_entries,
  validation_path: "abbreviation_entries",
)
#let symbol_entries_for_glossarium = quati-abnt.common.components.prepare_entries_for_glossary(
  entries: symbol_entries,
  validation_path: "symbol_entries",
)
#let glossary_entries_for_glossarium = quati-abnt.common.components.prepare_entries_for_glossary(
  entries: glossary_entries,
  validation_path: "glossary_entries",
)

#glossarium.register-glossary(abbreviation_entries_for_glossarium)
#glossarium.register-glossary(symbol_entries_for_glossarium)
#glossarium.register-glossary(glossary_entries_for_glossarium)


// ## Template. Modelo.
#show: quati-abnt.links.configure(
  color: quati-abnt.links.style.color_of_hyperlinks,
)
#show: quati-abnt.footnotes.configure()
#show: apply_bibliography_to_document
#show: it => quati-abnt.academic_work.template(
  it,
  metadata: metadata_of_document,

  // Define the font size for common text.
  base_font_size: quati-abnt.common.style.font_size_of_document_by_default,

  // Define the font family to be used on each context.
  font_family_of_common_text: quati-abnt.common.style.font_family_of_serif_text,
  font_family_of_highlighted_text: quati-abnt.common.style.font_family_of_sans_serif_text,
  font_family_of_math_text: quati-abnt.common.style.font_family_of_math_equations,
  font_family_of_monospaced_text: quati-abnt.common.style.font_family_of_monospaced_text,

  // Define whether to use larger text as typographic highlight instead of uppercase.
  highlight_heading_with_larger_text: false,

  // Define whether the document is laid out for presentation on the anverso and verso.
  print_on_both_sides: false,

  // Set the logical title-page number; use the previous volume's final number plus one for later volumes.
  first_page_number: 1,

  // Define whether to number pages and print their numbers in the header.
  page_numbering_enabled: true,
)


// ## Content. Conteúdo.

// ### External elements. Elementos externos.
#include "content/external.typ"

// ### Pre-textual elements. Elementos pré-textuais.
#include "content/pre_textual.typ"

// ### Textual elements. Elementos textuais.
#include "content/textual/main.typ"

// ### Bibliography. Referências.
#bibliography("data/bibliography.bib")

// ### Post-textual elements. Elementos pós-textuais.
#include "content/post_textual.typ"

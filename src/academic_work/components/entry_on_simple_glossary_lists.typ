// # Entry on simple glossary list. Entrada em lista simples de glossário.

#import "../../common/packages.typ": glossarium
#import "../../common/style.typ": block_margin_of_common_text

#let format_title_of_glossary_entry = glossary_entry => {
  (
    grid(
      columns: (1fr, 4fr),
      column-gutter: block_margin_of_common_text,
      align: top,

      strong(glossary_entry.short), glossary_entry.long,
    )
  )
}

#let format_description_of_glossary_entry = glossary_entry => {}

#let format_back_references_of_glossary_entry = glossary_entry => {}

#let format_entry_of_glossary_for_document = (
  deduplicate-back-references: true,
  description-separator: "",
  disable-back-references: false,
  minimum-refs: 1,
  show-all: false,
  user-print-back-references: format_back_references_of_glossary_entry,
  user-print-description: format_description_of_glossary_entry,
  user-print-title: format_title_of_glossary_entry,
  entry,
) => context {
  let glossary_entry = entry
  if glossarium.count-refs(glossary_entry.key) != 0 {
    format_title_of_glossary_entry(glossary_entry)
  }
}

// This fixture deliberately imports only the package root. It is intended to
// fail when a public namespace or one of the documented public exports moves.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let public_api = (
  academic_work_template: quati-abnt.academic_work.template,
  article_template: quati-abnt.article.template,
  bibliography_template: quati-abnt.bibliography.template,
  prose_citation: quati-abnt.bibliography.cite_prose,
  abstract_component: quati-abnt.common.components.include_abstract,
  metadata_validator: quati-abnt.common.components.validate_document_metadata,
  language_parser: quati-abnt.common.components.parse_language_tag,
  abstract_lookup: quati-abnt.common.components.get_abstract_for_language,
  title_component: quati-abnt.common.components.print_title,
  title_entry_component: quati-abnt.common.components.print_title_entry,
  footnote_template: quati-abnt.footnote.template,
  link_template: quati-abnt.link.template,
  editorial_note_template: quati-abnt.note.template,
  todo_note: quati-abnt.note.todo_note,
)

#assert(public_api.len() == 14)

Public API smoke test.

#assert(quati-abnt.common.components.parse_language_tag("pt-BR").canonical == "pt-br")
#assert(quati-abnt.common.components.parse_language_tag("zh-Hant-TW").canonical == "zh-hant-tw")

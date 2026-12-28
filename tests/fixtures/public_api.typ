// This fixture deliberately imports only the package root. It is intended to
// fail when a public namespace or one of the documented public exports moves.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let configured_editorial_notes = quati-abnt.editorial_notes.configure()
#let (
  closed_discussion_note,
  create_status_note,
  done_note,
  editorial_note,
  open_discussion_note,
  progress_note,
  todo_note,
) = configured_editorial_notes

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
  footnote_template: quati-abnt.footnote.template,
  links_configure: quati-abnt.links.configure,
  editorial_notes_configure: quati-abnt.editorial_notes.configure,
  editorial_note: editorial_note,
  todo_note: todo_note,
)

#assert(public_api.len() == 14)
#assert("configure" in quati-abnt.editorial_notes)
#assert(not ("editorial_note" in quati-abnt.editorial_notes))
#assert(not ("todo_note" in quati-abnt.editorial_notes))
#assert("editorial_note" in configured_editorial_notes)
#assert("create_status_note" in configured_editorial_notes)
#assert("todo_note" in configured_editorial_notes)
#assert("progress_note" in configured_editorial_notes)
#assert("done_note" in configured_editorial_notes)
#assert("open_discussion_note" in configured_editorial_notes)
#assert("closed_discussion_note" in configured_editorial_notes)

Public API smoke test.

#let portuguese_tag = quati-abnt.common.components.parse_language_tag(language_tag: "pt-BR")
#assert(portuguese_tag.lang == "pt")
#assert(portuguese_tag.script == auto)
#assert(portuguese_tag.region == "BR")
#assert(portuguese_tag.canonical == "pt-br")

#let traditional_chinese_tag = quati-abnt.common.components.parse_language_tag(language_tag: "zh-Hant-TW")
#assert(traditional_chinese_tag.lang == "zh")
#assert(traditional_chinese_tag.script == "hant")
#assert(traditional_chinese_tag.region == "TW")
#assert(traditional_chinese_tag.canonical == "zh-hant-tw")

#assert("configure" in quati-abnt.links)
#assert(not ("template" in quati-abnt.links))
#assert(not ("color_of_links" in quati-abnt.links))

// # List of tables. Lista de tabelas.
// NBR 14724:2024 4.2.1.10

#import "../../common/components/font_family.typ": font_family_for_highlighted_text_state
#import "../../common/components/validation.typ": require_content
#import "../components/entry_on_outline_lists.typ": format_outline_entry

#let include_list_of_tables(
  element_title: "Lista de tabelas",
) = context {
  require_content(element_title, "element_title")

  set text(
    font: font_family_for_highlighted_text_state.get(),
  )

  show outline.entry: format_outline_entry

  outline(
    title: element_title,
    target: figure.where(kind: table),
  )
}

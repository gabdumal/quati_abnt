// # List of tables. Lista de tabelas.
// NBR 14724:2024 §4.2.1.10.

#import "../../common/components/font_family.typ": font_family_of_highlighted_text_state
#import "../../common/components/validation.typ": require_content
#import "../components/entry_on_outline_lists.typ": format_entry_of_outline

#let include_list_of_tables(
  title: "Lista de tabelas",
) = context {
  require_content(title, "title")

  set text(
    font: font_family_of_highlighted_text_state.get(),
  )

  show outline.entry: format_entry_of_outline

  outline(
    title: title,
    target: figure.where(kind: table),
  )
}

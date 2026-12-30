// # List of figures. Lista de ilustrações.
// NBR 14724:2024 §4.2.1.9.

#import "../../common/components/font_family.typ": font_family_of_highlighted_text_state
#import "../../common/components/validation.typ": require_content
#import "../components/entry_on_outline_lists.typ": format_entry_of_outline

#let include_list_of_figures(
  title: "Lista de ilustrações",
) = context {
  require_content(title, "title")

  set text(
    font: font_family_of_highlighted_text_state.get(),
  )

  show outline.entry: it => {
    let figure_kind = it.element.kind
    if figure_kind != table {
      format_entry_of_outline(it)
    }
  }

  outline(
    title: title,
    target: figure,
  )
}

// # List of figures. Lista de ilustrações.
// NBR 14724:2024 4.2.1.9

#import "../../common/components/font_family.typ": font_family_for_highlighted_text_state
#import "../../common/components/validation.typ": require_content
#import "../components/entry_on_outline_lists.typ": format_outline_entry

#let include_list_of_figures(
  element_title: "Lista de ilustrações",
) = context {
  require_content(element_title, "element_title")

  set text(
    font: font_family_for_highlighted_text_state.get(),
  )

  show outline.entry: it => {
    let kind = it.element.kind
    if kind != table {
      format_outline_entry(it)
    }
  }

  outline(
    title: element_title,
    target: figure,
  )
}

// # Outline lists. Listas de ilustrações e tabelas.
// NBR 14724:2024 §§4.2.1.9–10: entries follow source order and use a specific label, em dash, title, and page. Entry text uses the body typeface as a project convention; the dotted leader and right-aligned page number are project conventions. Row spacing inherits the active profile.

#import "../../common/components/font_family.typ": font_family_of_common_text_state
#import "heading.typ": include_pre_textual_list_heading

#let format_entry_of_outline(it) = block(above: auto, below: auto)[
  #link(
    it.element.location(),
    it.indented(
      it.prefix(),
      sym.dash.em + sym.space + it.inner(),
    ),
  )
]

#let include_list_of_outlines(
  title: none,
  target: none,
  exclude_tables: false,
) = context {
  set text(font: font_family_of_common_text_state.get())

  include_pre_textual_list_heading(title)

  show outline.entry: it => {
    if (not exclude_tables) or it.element.kind != table {
      format_entry_of_outline(it)
    }
  }

  outline(
    title: none,
    target: target,
  )
}

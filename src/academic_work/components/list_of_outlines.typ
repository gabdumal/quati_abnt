// # Outline lists. Listas de ilustrações e tabelas.
// NBR 14724:2024 §§4.2.1.9–10: entries follow source order and use a specific label, em dash, title, and page. Entry text uses the body typeface as a project convention; the dotted leader and right-aligned page number are project conventions. Row spacing inherits the active profile.

#import "heading.typ": include_pre_textual_list_heading
#import "../../common/components/validation.typ": (
  require_any_type, require_boolean, require_content, require_font_family,
)


#let format_entry_of_outline(it) = {
  require_content(it, "it")
  block(above: auto, below: auto)[
    #link(
      it.element.location(),
      it.indented(
        it.prefix(),
        sym.dash.em + sym.space + it.inner(),
      ),
    )
  ]
}


#let include_list_of_outlines(
  title: none,
  target: none,
  exclude_tables: false,
  font_family_of_common_text: none,
) = context {
  require_content(title, "title")
  require_any_type(
    target,
    "target",
    (selector, function, str, regex, label, location),
    "a Typst selector, element function, string, regular expression, label, or location",
  )
  require_boolean(exclude_tables, "exclude_tables")
  require_font_family(font_family_of_common_text, "font_family_of_common_text")
  set text(font: font_family_of_common_text)
  include_pre_textual_list_heading(title)

  show outline.entry: it => {
    if (not exclude_tables) or it.element.kind != table {
      format_entry_of_outline(it)
    }
  }

  outline(title: none, target: target)
}


// ## List of figures. Lista de ilustrações.
// NBR 14724:2024 §4.2.1.9: items follow document order and show the specific name, dash, title, and page.
// The project keeps illustration kinds in one list unless separate lists are needed.

#let include_list_of_figures(
  title: "Lista de ilustrações",
  font_family_of_common_text: none,
) = include_list_of_outlines(
  title: title,
  target: figure,
  exclude_tables: true,
  font_family_of_common_text: font_family_of_common_text,
)


// # List of tables. Lista de tabelas.
// NBR 14724:2024 §4.2.1.10: each item shows “Tabela”, its sequence number, a dash, title, and page.

#let include_list_of_tables(
  title: "Lista de tabelas",
  font_family_of_common_text: none,
) = include_list_of_outlines(
  title: title,
  target: figure.where(kind: table),
  font_family_of_common_text: font_family_of_common_text,
)

// # Outline lists. Listas de ilustrações e tabelas.
// NBR 14724:2024 §§4.2.1.9–10: figure and table entries follow document order and show designation, number, em dash, title, and page. Dotted leaders and right-aligned page numbers are Quati conventions.

#import "heading.typ": include_pre_textual_list_heading
#import "../../common/components/validation.typ": (
  require_any_type, require_boolean, require_content, require_font_family,
)


// Mirror Typst 0.15.1's figure outlining rule for page-presence checks.
#let is_figure_in_outline = (figure_element, exclude_tables: false) => {
  (
    figure_element.outlined
      and (figure_element.caption != none or figure_element.numbering != none)
      and (not exclude_tables or figure_element.kind != table)
  )
}

#let link_outline_entry(it, body) = link(
  it.element.location(),
  body,
)

#let format_entry_of_outline(it) = {
  require_content(it, "it")
  block(above: auto, below: auto)[
    #link_outline_entry(
      it,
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
    if is_figure_in_outline(it.element, exclude_tables: exclude_tables) {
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

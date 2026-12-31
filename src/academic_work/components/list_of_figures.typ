// # List of figures. Lista de ilustrações.
// NBR 14724:2024 §4.2.1.9: items follow document order and show the specific name, dash, title, and page.
// The project keeps illustration kinds in one list unless separate lists are needed.

#import "list_of_outlines.typ": include_list_of_outlines

#let include_list_of_figures(
  title: "Lista de ilustrações",
  font_family_of_common_text: none,
) = include_list_of_outlines(
  title: title,
  target: figure,
  exclude_tables: true,
  font_family_of_common_text: font_family_of_common_text,
)

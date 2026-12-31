// # List of figures page. Página da lista de ilustrações.
// NBR 14724:2024 §4.2.1.9.

#import "../../components/list_of_outlines.typ": include_list_of_figures
#import "../../components/page.typ": include_page_for_pre_textual_list

#let include_page_for_list_of_figures(
  title: "Lista de ilustrações",
  font_family_of_common_text: none,
  print_on_both_sides: false,
) = include_page_for_pre_textual_list(
  include_list_of_figures(
    title: title,
    font_family_of_common_text: font_family_of_common_text,
  ),
  print_on_both_sides: print_on_both_sides,
)

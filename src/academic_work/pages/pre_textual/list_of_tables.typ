// # List of tables page. Página da lista de tabelas.
// NBR 14724:2024 §4.2.1.10.

#import "../../components/list_of_outlines.typ": include_list_of_tables
#import "../../components/page.typ": include_page_for_pre_textual_list

#let include_page_for_list_of_tables(
  title: "Lista de tabelas",
  font_family_of_common_text: none,
  print_on_both_sides: false,
) = include_page_for_pre_textual_list(
  include_list_of_tables(
    title: title,
    font_family_of_common_text: font_family_of_common_text,
  ),
  print_on_both_sides: print_on_both_sides,
)

// # List of tables page. Página da lista de tabelas.
// NBR 14724:2024 §4.2.1.10.

#import "../../components/list_of_tables.typ": include_list_of_tables
#import "../../components/page.typ": include_page_for_pre_textual_list

#let include_page_for_list_of_tables(
  title: "Lista de tabelas",
) = include_page_for_pre_textual_list(
  include_list_of_tables(title: title),
)

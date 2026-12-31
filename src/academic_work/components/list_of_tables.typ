// # List of tables. Lista de tabelas.
// NBR 14724:2024 §4.2.1.10: each item shows “Tabela”, its sequence number, a dash, title, and page.

#import "list_of_outlines.typ": include_list_of_outlines

#let include_list_of_tables(
  title: "Lista de tabelas",
  font_family_of_common_text: none,
) = include_list_of_outlines(
  title: title,
  target: figure.where(kind: table),
  font_family_of_common_text: font_family_of_common_text,
)

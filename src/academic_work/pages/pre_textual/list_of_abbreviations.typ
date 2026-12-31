// # List of abbreviations and acronyms. Lista de abreviaturas e siglas.
// NBR 14724:2024 §4.2.1.11: entries are alphabetical and show the full expression.
// A combined list is a project convention; the standard recommends separate lists by type.

#import "../../components/simple_pre_textual_list.typ": include_simple_pre_textual_list

#let include_page_for_list_of_abbreviations(
  entries,
  invisible: false,
  print_on_both_sides: false,
) = include_simple_pre_textual_list(
  entries,
  title: "Lista de abreviaturas e siglas",
  invisible: invisible,
  print_on_both_sides: print_on_both_sides,
)

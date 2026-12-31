// # List of symbols. Lista de símbolos.
// NBR 14724:2024 §4.2.1.12: the supplied entry array must follow first-appearance order in the text; the renderer preserves that order.

#import "../../components/simple_pre_textual_list.typ": include_simple_pre_textual_list

#let include_page_for_list_of_symbols(
  invisible: false,
  entries: none,
) = include_simple_pre_textual_list(
  title: "Lista de símbolos",
  entries: entries,
  invisible: invisible,
)

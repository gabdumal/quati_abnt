// # Title. Título do trabalho.

#import "../../common/style.typ": font_size_for_common_text

#let print_title(
  main_title: "Título do trabalho",
  subtitle: none,
  with_weight: true,
) = {
  let weight = if with_weight { "bold" } else { "regular" }
  set text(weight: weight)
  [#main_title#if subtitle != none [: #text(weight: "regular")[#subtitle]]]
}

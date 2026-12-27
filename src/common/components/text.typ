// # Text. Texto.

#import "validation.typ": require_string

#let capitalize_first_letter(it) = {
  require_string(it, "it")
  upper(it.at(0)) + it.slice(1)
}

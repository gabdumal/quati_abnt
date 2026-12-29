// # Quotes. Citações.
// NBR 10520:2023 7.1, 7.1.1.

#import "../common/style.typ": (
  font_size_for_common_text, font_size_for_smaller_text, leading_for_common_text, simple_leading_for_smaller_text,
  simple_spacing_for_smaller_text, spacing_for_common_text,
)
#import "../common/components/validation.typ": require_boolean, require_content


// ## Formatting. Formatação.
#let format_quote(
  it,
  indent: true,
  smaller_text: true,
) = {
  require_content(it, "it")
  require_boolean(indent, "indent")
  require_boolean(smaller_text, "smaller_text")

  let font_size = font_size_for_common_text
  let leading = leading_for_common_text
  let spacing = spacing_for_common_text

  if smaller_text {
    font_size = font_size_for_smaller_text
    leading = simple_leading_for_smaller_text
    spacing = simple_spacing_for_smaller_text
  }

  set text(size: font_size)
  set par(
    first-line-indent: 0pt,
    leading: leading,
    spacing: spacing,
  )

  block(
    above: spacing,
    below: spacing,
    breakable: true,
    pad(
      left: if indent { 4cm } else { 0cm },
    )[
      #it.body
      #if it.attribution != none [#it.attribution]
    ],
  )
}


// ## Configuration. Configuração.
#let configure() = doc => {
  require_content(doc, "doc")

  show quote: quote_element => {
    if quote_element.block {
      format_quote(quote_element)
    } else {
      quote_element
    }
  }

  doc
}

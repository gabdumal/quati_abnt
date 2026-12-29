// # Quotes. Citações.
// NBR 10520:2023 7.1, 7.1.1.

#import "../common/style.typ": leading_of_one, scale_for_smaller_text
#import "../common/components/validation.typ": require_boolean, require_content


// ## Formatting. Formatação.
#let format_quote(
  it,
  attribution: none,
  indent: true,
  smaller_text: true,
) = context {
  require_content(it, "it")
  require_boolean(indent, "indent")
  require_boolean(smaller_text, "smaller_text")
  if attribution != none { require_content(attribution, "attribution") }

  // Resolve all relative dimensions against the surrounding text, not the reduced quotation size.
  let common_text_size = text.size
  let quote_font_size = if smaller_text {
    common_text_size * scale_for_smaller_text
  } else {
    common_text_size
  }
  let block_spacing = common_text_size * leading_of_one

  set text(size: quote_font_size)
  set par(
    first-line-indent: 0pt,
    leading: common_text_size * leading_of_one,
    spacing: 0pt,
  )

  block(
    above: block_spacing,
    below: block_spacing,
    breakable: true,
    width: 100%,
  )[
    #pad(left: if indent { 4cm } else { 0cm })[
      #it
      #if attribution != none [#attribution]
    ]
  ]
}


// ## Configuration. Configuração.
#let configure() = doc => {
  require_content(doc, "doc")

  show quote: quote_element => {
    if quote_element.block {
      format_quote(
        quote_element.body,
        attribution: quote_element.attribution,
      )
    } else {
      quote_element
    }
  }

  doc
}

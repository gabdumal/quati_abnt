// # Quotes. Citações.
// NBR 10520:2023 §7.1, §7.1.1.

#import "../common/style.typ": factor_of_single_line_spacing, font_scale_of_smaller_text
#import "../common/components/validation.typ": require_boolean, require_content


// ## Formatting. Formatação.
#let format_quotation(
  it,
  attribution: none,
  indentation: true,
  smaller_font: true,
) = context {
  // NBR 10520:2023 §7.1.1: quotations longer than three lines use a distinct block, smaller type, and simple spacing. The 4 cm left indent is recommended by 7.1.1; the 0.916667 size factor is the project convention.
  require_content(it, "it")
  require_boolean(indentation, "indentation")
  require_boolean(smaller_font, "smaller_font")
  if attribution != none { require_content(attribution, "attribution") }

  // Resolve all relative dimensions against the surrounding text, not the reduced quotation size.
  let font_size_of_surrounding_text = text.size
  let font_size_of_quotation = if smaller_font {
    font_size_of_surrounding_text * font_scale_of_smaller_text
  } else {
    font_size_of_surrounding_text
  }
  let line_leading_of_quotation = font_size_of_quotation * factor_of_single_line_spacing
  let paragraph_spacing_of_quotation = font_size_of_quotation * factor_of_single_line_spacing

  block(
    above: auto,
    below: auto,
    breakable: true,
    width: 100%,
  )[
    #set text(size: font_size_of_quotation)
    #set par(
      first-line-indent: 0pt,
      leading: line_leading_of_quotation,
      spacing: paragraph_spacing_of_quotation,
    )

    #pad(left: if indentation { 4cm } else { 0cm })[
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
      format_quotation(
        quote_element.body,
        attribution: quote_element.attribution,
      )
    } else {
      quote_element
    }
  }

  doc
}

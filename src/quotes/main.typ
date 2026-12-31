// # Quotes. Citações.
// NBR 10520:2023 §7.1, §7.1.1.

#import "../common/style.typ": (
  font_size_of_common_text, font_size_of_smaller_text, line_leading_of_simple_text,
  paragraph_spacing_of_simple_text,
)
#import "../common/components/validation.typ": require_boolean, require_content


// ## Formatting. Formatação.
#let format_quotation(
  body,
  attribution: none,
  indentation: true,
  smaller_font: true,
) = context {
  // NBR 10520:2023 §7.1.1: quotations longer than three lines use a distinct block, smaller type, and simple spacing. The 4 cm left indent is recommended by 7.1.1; the 0.916667 size scale is the project convention.
  require_content(body, "body")
  require_boolean(indentation, "indentation")
  require_boolean(smaller_font, "smaller_font")
  if attribution != none { require_content(attribution, "attribution") }

  let font_size_of_quotation = if smaller_font {
    font_size_of_smaller_text
  } else {
    font_size_of_common_text
  }
  block(
    above: auto,
    below: auto,
    breakable: true,
    width: 100%,
  )[
    #set text(size: font_size_of_quotation)
    #set par(
      first-line-indent: 0pt,
      leading: line_leading_of_simple_text,
      spacing: paragraph_spacing_of_simple_text,
    )

    #pad(left: if indentation { 4cm } else { 0cm })[
      #body
      #if attribution != none [#attribution]
    ]
  ]
}


// ## Configuration. Configuração.
#let configure() = {
  let apply_quotes = doc => {
    require_content(doc, "doc")

    show quote: it => {
      if it.block {
        format_quotation(
          it.body,
          attribution: it.attribution,
        )
      } else {
        it
      }
    }

    doc
  }

  (
    apply: apply_quotes,
  )
}

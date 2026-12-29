// # Epigraph. Epígrafe.
// NBR 14724:2024 4.2.1.6

#import "../../quotes/main.typ": format_quote
#import "../../common/components/validation.typ": require_boolean, require_content

// NBR 14724:2024 4.2.1.6, NBR 14724:2024 5.2.4, NBR 14724:2024 5.5
#let include_epigraph(
  indent: true,
  smaller_text: true,
  body,
) = context {
  require_boolean(indent, "indent")
  require_boolean(smaller_text, "smaller_text")
  require_content(body, "body")

  show quote: quote_element => format_quote(
    quote_element,
    indent: indent,
    smaller_text: smaller_text,
  )

  body
}

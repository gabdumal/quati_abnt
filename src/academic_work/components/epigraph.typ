// # Epigraph. Epígrafe.
// NBR 14724:2024 §4.2.1.6.

#import "../../quotes/main.typ": format_quotation
#import "../../common/components/validation.typ": require_boolean, require_content

// NBR 14724:2024 §4.2.1.6, §5.2.4, and 5.5.
#let include_epigraph(
  indentation: true,
  smaller_font: false,
  it,
) = {
  require_boolean(indentation, "indentation")
  require_boolean(smaller_font, "smaller_font")
  require_content(it, "it")

  // A block quote is formatted by the shared quote show rule. Unwrap it so the epigraph applies its requested font size only once.
  let body = it
  let attribution = none
  if it.func() == quote and it.block {
    body = it.body
    attribution = it.attribution
  }

  format_quotation(
    body,
    attribution: attribution,
    indentation: indentation,
    smaller_font: smaller_font,
  )
}

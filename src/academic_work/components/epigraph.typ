// # Epigraph. Epígrafe.
// NBR 14724:2024 4.2.1.6

#import "../../quotes/main.typ": format_quotation
#import "../../common/components/validation.typ": require_boolean, require_content

// NBR 14724:2024 4.2.1.6, NBR 14724:2024 5.2.4, NBR 14724:2024 5.5
#let include_epigraph_for_academic_work(
  indentation: true,
  smaller_font: true,
  it,
) = {
  require_boolean(indentation, "indentation")
  require_boolean(smaller_font, "smaller_font")
  require_content(it, "it")

  format_quotation(
    it,
    indentation: indentation,
    smaller_font: smaller_font,
  )
}

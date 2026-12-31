// # Epigraph. Epígrafe.
// NBR 14724:2024 §4.2.1.6.

#import "../../components/epigraph.typ": include_epigraph
#import "../../components/page.typ": suppress_page_number_for_page
#import "../../../common/components/validation.typ": require_boolean, require_content

// NBR 14724:2024 §4.2.1.6, §5.2.4, and 5.5. Epigraph on pre-textual elements can present a quote without following long quote formatting, as determined by NBR 14724:2024 §4.2.1.6.
#let include_page_for_epigraph(
  body,
  indentation: true,
  smaller_font: false,
  print_on_both_sides: false,
) = context {
  require_boolean(indentation, "indentation")
  require_boolean(smaller_font, "smaller_font")
  require_boolean(print_on_both_sides, "print_on_both_sides")
  require_content(body, "body")

  suppress_page_number_for_page(
    [
      #page(
        // The epigraph has no title or section numbering. The epigraph is aligned to the bottom.
        align(
          bottom,
          {
            include_epigraph(
              indentation: indentation,
              smaller_font: smaller_font,
              body,
            )
          },
        ),
      )

      #if print_on_both_sides {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

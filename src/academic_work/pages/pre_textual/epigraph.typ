// # Epigraph. Epígrafe.
// NBR 14724:2024 4.2.1.6

#import "../../components/epigraph.typ": include_epigraph_for_academic_work
#import "../../components/heading.typ": allow_content_to_continue_on_page
#import "../../components/page.typ": suppress_page_number_for_page, state_for_odd_page_filtering
#import "../../../common/components/validation.typ": require_boolean, require_content

// NBR 14724:2024 4.2.1.6, NBR 14724:2024 5.2.4, NBR 14724:2024 5.5
// Epigraph on pre-textual elements can present a quote without following long quote formatting, as determined by NBR 14724:2024 4.2.1.6.
#let include_page_for_epigraph(
  indentation: true,
  smaller_font: false,
  it,
) = context {
  require_boolean(indentation, "indentation")
  require_boolean(smaller_font, "smaller_font")
  require_content(it, "it")

  suppress_page_number_for_page(
    allow_content_to_continue_on_page()[
      #page(
        // Epigraph should not have title or numbering.
        // Epigraph should be aligned to the bottom.
        align(bottom, {
          include_epigraph_for_academic_work(
            indentation: indentation,
            smaller_font: smaller_font,
            it,
          )
        }),
      )

      #if not state_for_odd_page_filtering.get() {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

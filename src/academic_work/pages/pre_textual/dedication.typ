// # Dedication. Dedicatória.
// NBR 14724:2024 §4.2.1.4 and §5.2.4.

#import "../../components/page.typ": suppress_page_number_for_page, state_for_odd_page_filtering
#import "../../../common/components/validation.typ": require_content

#let include_page_for_dedication(
  it,
) = context {
  require_content(it, "it")

  suppress_page_number_for_page(
    [
      #page()[
        // The dedication has no title or section numbering. The dedication begins around the middle of the page, is right-aligned, and rests at the bottom.
        #align(end + bottom)[
          #box(width: 50%)[
            #set align(start)
            #it
          ]
        ]
      ]

      #if not state_for_odd_page_filtering.get() {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

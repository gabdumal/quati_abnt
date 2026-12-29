// # Dedication. Dedicatória.
// NBR 14724:2024 4.2.1.4, NBR 14724:2024 5.2.4

#import "../../components/heading.typ": allow_content_to_continue_on_page
#import "../../components/page.typ": suppress_page_number_for_page, state_for_odd_page_filtering
#import "../../../common/components/validation.typ": require_content

#let include_page_for_dedication(
  it,
) = context {
  require_content(it, "it")

  suppress_page_number_for_page(
    allow_content_to_continue_on_page()[
      #page()[
        // Dedication should not have title or numbering.
        // Dedication should start from the middle of the page to the right, and aligned to the bottom.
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

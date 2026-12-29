// # Acknowledgments. Agradecimentos.
// NBR 14724:2024 4.2.1.6

#import "../../components/heading.typ": allow_content_to_continue_on_page
#import "../../components/page.typ": suppress_page_number_for_page, state_for_odd_page_filtering
#import "../../../common/components/validation.typ": require_content

#let include_page_for_acknowledgments(
  title: "Agradecimentos",
  it,
) = context {
  require_content(title, "title")
  require_content(it, "it")

  suppress_page_number_for_page(
    allow_content_to_continue_on_page()[
      #page()[
        #heading(
          numbering: none,
          outlined: false,
        )[
          #title
        ]
        #it
      ]

      #if not state_for_odd_page_filtering.get() {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

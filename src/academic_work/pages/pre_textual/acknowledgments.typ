// # Acknowledgments. Agradecimentos.
// NBR 14724:2024 §4.2.1.6.

#import "../../components/page.typ": suppress_page_number_for_page, print_on_both_sides_state
#import "../../../common/components/validation.typ": require_content

#let include_page_for_acknowledgments(
  title: "Agradecimentos",
  it,
) = context {
  require_content(title, "title")
  require_content(it, "it")

  suppress_page_number_for_page(
    [
      #page()[
        #heading(
          numbering: none,
          outlined: false,
        )[
          #title
        ]
        #it
      ]

      #if print_on_both_sides_state.get() {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

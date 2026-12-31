// # Acknowledgments. Agradecimentos.
// NBR 14724:2024 §4.2.1.6.

#import "../../components/page.typ": suppress_page_number_for_page
#import "../../../common/components/validation.typ": require_boolean, require_content

#let include_page_for_acknowledgments(
  body,
  title: "Agradecimentos",
  print_on_both_sides: false,
) = context {
  require_content(title, "title")
  require_content(body, "body")
  require_boolean(print_on_both_sides, "print_on_both_sides")

  suppress_page_number_for_page(
    [
      #page()[
        #heading(
          numbering: none,
          outlined: false,
        )[
          #title
        ]
        #body
      ]

      #if print_on_both_sides {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

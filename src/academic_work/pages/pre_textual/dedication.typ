// # Dedication. Dedicatória.
// NBR 14724:2024 §4.2.1.4 and §5.2.4.

#import "../../components/page.typ": suppress_page_number_for_page
#import "../../../common/components/validation.typ": require_boolean, require_content

#let include_page_for_dedication(
  body,
  print_on_both_sides: false,
) = context {
  require_content(body, "body")
  require_boolean(print_on_both_sides, "print_on_both_sides")

  suppress_page_number_for_page(
    [
      #page()[
        // The dedication has no title or section numbering. The dedication begins around the middle of the page, is right-aligned, and rests at the bottom.
        #align(end + bottom)[
          #box(width: 50%)[
            #set align(start)
            #body
          ]
        ]
      ]

      #if print_on_both_sides {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

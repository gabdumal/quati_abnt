// # Errata. Errata.
// NBR 14724:2024 4.2.1.2

#import "../../components/heading.typ": not_start_on_new_page
#import "../../components/page.typ": not_number_page, should_consider_only_odd_pages
#import "../../../common/components/validation.typ": require_content

#let include_errata_page(
  element_title: "Errata",
  body,
) = context {
  require_content(element_title, "element_title")
  require_content(body, "body")

  not_number_page(
    not_start_on_new_page()[
      #page()[
        #heading(
          numbering: none,
          outlined: false,
        )[
          #element_title
        ]
        #body
      ]

      #if not should_consider_only_odd_pages.get() {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

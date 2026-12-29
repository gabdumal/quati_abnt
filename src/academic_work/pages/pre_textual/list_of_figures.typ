// # List of figures. Lista de ilustrações.
// NBR 14724:2024 4.2.1.9

#import "../../components/heading.typ": allow_content_to_continue_on_page
#import "../../components/list_of_figures.typ": include_list_of_figures
#import "../../components/page.typ": suppress_page_number_for_page, state_for_odd_page_filtering
#import "../../../common/components/validation.typ": require_content

#let include_page_for_list_of_figures(
  title: "Lista de ilustrações",
) = context {
  require_content(title, "title")

  suppress_page_number_for_page(
    allow_content_to_continue_on_page()[
      #page()[
        #include_list_of_figures(title: title)
      ]

      #if not state_for_odd_page_filtering.get() {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

// # Abstract. Resumo.
// NBR 14724:2024 4.2.1.7, NBR 14724:2024 4.2.1.8.

#import "../../../common/components/abstract.typ": include_abstract_for_document
#import "../../components/heading.typ": allow_content_to_continue_on_page
#import "../../components/page.typ": suppress_page_number_for_page, state_for_odd_page_filtering

#let include_page_for_abstract(
  metadata_of_language: none,
  language_tag_of_main_language: none,
) = context {
  suppress_page_number_for_page(
    allow_content_to_continue_on_page()[
      #page()[
        #include_abstract_for_document(
          metadata_of_language: metadata_of_language,
          language_tag_of_main_language: language_tag_of_main_language,
        )
      ]

      #if not state_for_odd_page_filtering.get() {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

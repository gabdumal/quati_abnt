// # Abstract. Resumo.
// NBR 14724:2024 4.2.1.7, NBR 14724:2024 4.2.1.8.

#import "../../../common/components/abstract.typ": include_abstract
#import "../../components/heading.typ": not_start_on_new_page
#import "../../components/page.typ": not_number_page, should_consider_only_odd_pages

#let include_abstract_page(
  language_entry: none,
  main_language: none,
) = context {
  not_number_page(
    not_start_on_new_page()[
      #page()[
        #include_abstract(
          language_entry: language_entry,
          main_language: main_language,
        )
      ]

      #if not should_consider_only_odd_pages.get() {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

// # Abstract. Resumo.
// NBR 14724:2024 §4.2.1.7 and §4.2.1.8.

#import "../../../common/components/abstract.typ": include_abstract
#import "../../components/page.typ": suppress_page_number_for_page
#import "../../../common/components/validation.typ": require_boolean
#import "../../../common/style.typ": spacing_equal_to_empty_line

#let include_page_for_abstract(
  metadata_of_language: none,
  language_tag_of_main_language: none,
  print_on_both_sides: false,
) = context {
  require_boolean(print_on_both_sides, "print_on_both_sides")

  suppress_page_number_for_page(
    [
      #page()[
        #include_abstract(
          metadata_of_language: metadata_of_language,
          language_tag_of_main_language: language_tag_of_main_language,
          spacing_to_keywords: spacing_equal_to_empty_line * 2,
        )
      ]

      #if print_on_both_sides {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

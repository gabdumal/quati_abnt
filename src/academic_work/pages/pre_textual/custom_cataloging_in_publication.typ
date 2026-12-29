// # Custom cataloging-in-publication. Ficha catalográfica customizada.
// NBR 14724:2024 4.2.1.1.2

#import "../../../common/components/font_family.typ": font_family_of_highlighted_text_state
#import "../../components/heading.typ": allow_content_to_continue_on_page
#import "../../components/page.typ": exclude_page_from_document_page_count, suppress_page_number_for_page
#import "../../../common/components/validation.typ": require_content

#let include_page_for_custom_cataloging_in_publication(
  it,
) = context {
  require_content(it, "it")
  set page(
    margin: 0cm,
  )
  set text(
    font: font_family_of_highlighted_text_state.get(),
  )

  suppress_page_number_for_page(
    allow_content_to_continue_on_page()[
      // The UFJF manual (2023), section 2.4, excludes cataloging data from the page count.
      #exclude_page_from_document_page_count(it)
    ],
  )
}

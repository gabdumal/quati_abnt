// # Custom cataloging-in-publication. Ficha catalográfica customizada.
// NBR 14724:2024 §4.2.1.1.2.

#import "../../components/page.typ": exclude_content_from_page_count, suppress_page_number_for_page
#import "../../../common/components/validation.typ": require_content, require_font_family, require_positive_integer

#let include_page_for_custom_cataloging_in_publication(
  body,
  font_family_of_highlighted_text: none,
  first_page_number: 1,
) = context {
  require_content(body, "body")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_positive_integer(first_page_number, "first_page_number")
  set page(
    margin: 0cm,
  )
  set text(
    font: font_family_of_highlighted_text,
  )

  suppress_page_number_for_page(
    [
      #page()[
        #exclude_content_from_page_count(
          body,
          first_page_number: first_page_number,
        )
      ]
    ],
  )
}

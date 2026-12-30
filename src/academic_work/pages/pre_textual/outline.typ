// # Outline. Sumário.
// NBR 6027:2012 §4 and NBR 14724:2024 §4.2.1.13.

#import "../../../common/components/font_family.typ": font_family_of_highlighted_text_state
#import "../../../common/components/heading.typ": format_content_of_heading, style_heading
#import "../../../common/template.typ": state_for_highlight_heading_with_larger_text
#import "../../components/page.typ": state_for_odd_page_filtering, suppress_page_number_for_page
#import "../../../common/components/validation.typ": require_content

#let include_page_for_outline(
  title: "Sumário",
) = context {
  require_content(title, "title")

  let font_family_of_highlighted_text = font_family_of_highlighted_text_state.get()

  set text(
    font: font_family_of_highlighted_text,
  )

  suppress_page_number_for_page(
    [
      #page()[
        #show outline.entry: it => {
          let (
            font_size_of_heading,
            line_leading_of_heading,
            paragraph_spacing_of_heading,
            should_capitalize_heading,
            font_weight_of_heading,
            text_style_heading,
            should_underline_heading,
          ) = style_heading(
            highlight_heading_with_larger_text: state_for_highlight_heading_with_larger_text.get(),
            font_size_of_active_text: text.size,
            line_leading_of_active_flow: par.leading,
            paragraph_spacing_of_active_flow: par.spacing,
            it,
          )

          set text(
            font: font_family_of_highlighted_text,
            size: font_size_of_heading,
            weight: font_weight_of_heading,
            style: text_style_heading,
          )

          set par(
            leading: line_leading_of_heading,
            spacing: paragraph_spacing_of_heading,
            first-line-indent: 0cm,
          )

          let outline_entry_prefix = it.prefix()
          outline_entry_prefix = format_content_of_heading(
            should_capitalize_heading: should_capitalize_heading,
            should_underline_heading: should_underline_heading,
            outline_entry_prefix,
          )

          let outline_entry_content = format_content_of_heading(
            should_capitalize_heading: should_capitalize_heading,
            should_underline_heading: should_underline_heading,
            it.inner(),
          )

          // Keep outline entries one active paragraph-spacing interval apart.
          block(
            below: auto,
          )[
            #link(
              it.element.location(),
              it.indented(
                [#outline_entry_prefix],
                outline_entry_content,
              ),
            )
          ]
        }

        #outline(
          title: title,
          depth: 5,
          indent: 0cm,
        )
      ]

      #if not state_for_odd_page_filtering.get() {
        pagebreak(weak: true, to: "odd")
      }
    ],
  )
}

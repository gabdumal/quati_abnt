// # Outline. Sumário.
// NBR 6027:2012 §§4.1, 5.1–5.4, 5.7, 6.1–6.3; NBR 14724:2024 §§4.2.1.13, 5.2.3. Exclude pre-textual headings and use one grid column sized to the widest section indicator.

#import "../../../common/components/heading.typ": format_content_of_heading, style_heading
#import "../../components/heading.typ": include_pre_textual_list_heading
#import "../../components/list_of_outlines.typ": link_outline_entry
#import "../../components/page.typ": include_page_for_pre_textual_list
#import "../../../common/components/validation.typ": (
  require_boolean, require_content, require_font_family, require_one_of,
)

#let include_page_for_outline(
  title: "Sumário",
  font_family_of_highlighted_text: none,
  font_scale_of_heading_text: 1,
  print_on_both_sides: false,
) = context {
  require_content(title, "title")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_one_of(font_scale_of_heading_text, "font_scale_of_heading_text", (1, 1.083333))
  require_boolean(print_on_both_sides, "print_on_both_sides")

  // Outline entries inherit the profile's paragraph rhythm; relative em values follow each entry's text size.
  set text(font: font_family_of_highlighted_text)

  let outlined_headings = query(heading).filter(
    heading_element => heading_element.outlined and heading_element.level <= 5,
  )

  let style_of_heading = heading_element => style_heading(
    font_scale_of_heading_text: font_scale_of_heading_text,
    heading_element,
  )

  let style_entry = (heading_element, body) => {
    let (
      scale_of_heading_size,
      should_capitalize_heading,
      font_weight_of_heading,
      text_style_of_heading,
      should_underline_heading,
    ) = style_of_heading(heading_element)

    // Keep the entry as inline text so `measure` reads the actual glyph width, not a paragraph's layout box.
    text(
      format_content_of_heading(
        should_capitalize_heading: should_capitalize_heading,
        should_underline_heading: should_underline_heading,
        body,
      ),
      font: font_family_of_highlighted_text,
      size: scale_of_heading_size * 1em,
      weight: font_weight_of_heading,
      style: text_style_of_heading,
    )
  }

  // NBR 6027:2012 §5.2 recommends one shared title margin rather than a progressively indented hierarchy.
  // The code measures the widest section indicator while Typst retains entry discovery, counters, links, page references, and layout.
  let width_of_largest_section_indicator = outlined_headings.fold(0pt, (maximum_width, heading_element) => {
    if heading_element.numbering == none {
      maximum_width
    } else {
      let numbering_prefix = numbering(
        heading_element.numbering,
        ..counter(heading).at(heading_element.location()),
      )
      let (
        _,
        should_capitalize_heading,
        _,
        _,
        should_underline_heading,
      ) = style_of_heading(heading_element)
      let formatted_prefix = format_content_of_heading(
        should_capitalize_heading: should_capitalize_heading,
        should_underline_heading: should_underline_heading,
        numbering_prefix,
      )
      let width_of_prefix = measure(style_entry(heading_element, formatted_prefix)).width
      calc.max(maximum_width, width_of_prefix)
    }
  })

  // A grid gives every title one shared start position; `indented` cannot express a document-wide prefix column.
  show outline.entry: it => {
    let heading_element = it.element
    let (
      _,
      should_capitalize_heading,
      _,
      _,
      should_underline_heading,
    ) = style_of_heading(heading_element)
    let formatted_prefix = if heading_element.numbering == none {
      []
    } else {
      format_content_of_heading(
        should_capitalize_heading: should_capitalize_heading,
        should_underline_heading: should_underline_heading,
        it.prefix(),
      )
    }
    let prefix = if heading_element.numbering == none {
      []
    } else {
      style_entry(heading_element, formatted_prefix)
    }
    let body = format_content_of_heading(
      should_capitalize_heading: should_capitalize_heading,
      should_underline_heading: should_underline_heading,
      it.body(),
    )
    let inner = style_entry(
      heading_element,
      body + h(0.25em) + box(width: 1fr, it.fill) + h(0.25em) + text("\u{2060}") + it.page(),
    )

    link_outline_entry(
      it,
      {
        set par(first-line-indent: 0pt)
        grid(
          columns: (width_of_largest_section_indicator, 1fr),
          rows: auto,
          column-gutter: 0.5em,
          inset: 0pt,
          align: left + top,
          grid.cell(breakable: true)[#prefix],
          grid.cell(breakable: true)[#inner],
        )
      },
    )
  }

  include_page_for_pre_textual_list(
    [
      #include_pre_textual_list_heading(title)
      #outline(
        title: none,
        depth: 5,
        indent: 0pt,
      )
    ],
    print_on_both_sides: print_on_both_sides,
  )
}

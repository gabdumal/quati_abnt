// # Outline. Sumário.
// NBR 6027:2012 §§4.1, 5.1–5.4, 5.7, 6.1–6.3; NBR 14724:2024 §§4.2.1.13, 5.2.3. Pre-textual headings stay out of this outline; all entry titles, including post-textual elements, share the margin after the widest section indicator.

#import "../../../common/components/heading.typ": format_content_of_heading, style_heading
#import "../../components/heading.typ": include_pre_textual_list_heading
#import "../../components/page.typ": include_page_for_pre_textual_list
#import "../../../common/components/validation.typ": (
  require_boolean, require_content, require_font_family, require_one_of, require_positive_number,
)

#let include_page_for_outline(
  title: "Sumário",
  font_family_of_highlighted_text: none,
  heading_emphasis: "uppercase",
  heading_font_scale: 1.083333,
  print_on_both_sides: false,
) = context {
  require_content(title, "title")
  require_font_family(font_family_of_highlighted_text, "font_family_of_highlighted_text")
  require_one_of(heading_emphasis, "heading_emphasis", ("uppercase", "larger"))
  require_positive_number(heading_font_scale, "heading_font_scale")
  require_boolean(print_on_both_sides, "print_on_both_sides")

  let font_size_of_active_text = text.size
  let line_leading_of_active_flow = par.leading
  let paragraph_spacing_of_active_flow = par.spacing

  set text(font: font_family_of_highlighted_text)

  let outlined_headings = query(heading).filter(
    heading_element => heading_element.outlined and heading_element.level <= 5,
  )

  let style_of_heading = heading_element => style_heading(
    heading_emphasis: heading_emphasis,
    heading_font_scale: heading_font_scale,
    font_size_of_active_text: font_size_of_active_text,
    line_leading_of_active_flow: line_leading_of_active_flow,
    paragraph_spacing_of_active_flow: paragraph_spacing_of_active_flow,
    heading_element,
  )

  let style_entry = (heading_element, body) => {
    let (
      font_size_of_heading,
      line_leading_of_heading,
      paragraph_spacing_of_heading,
      _,
      font_weight_of_heading,
      text_style_of_heading,
      _,
    ) = style_of_heading(heading_element)

    text(
      font: font_family_of_highlighted_text,
      size: font_size_of_heading,
      weight: font_weight_of_heading,
      style: text_style_of_heading,
    )[
      #set par(
        leading: line_leading_of_heading,
        spacing: paragraph_spacing_of_heading,
        first-line-indent: 0pt,
      )
      #body
    ]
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
        _,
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

  // Typst's `indented` helper aligns wrapped continuation lines, and its native `fill` uses a fractional box so leaders stay on the title's line.
  show outline.entry: it => {
    let heading_element = it.element
    let (
      _,
      _,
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
    let prefix = box(
      width: width_of_largest_section_indicator,
      if heading_element.numbering == none {
        []
      } else {
        align(
          right,
          style_entry(heading_element, formatted_prefix),
        )
      },
    )
    let body = format_content_of_heading(
      should_capitalize_heading: should_capitalize_heading,
      should_underline_heading: should_underline_heading,
      it.body(),
    )
    let inner = style_entry(
      heading_element,
      body + h(0.25em) + box(width: 1fr, it.fill) + h(0.25em) + text("\u{2060}") + it.page(),
    )

    link(
      heading_element.location(),
      it.indented(prefix, inner, gap: 0.5em),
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

// # Outline. Sumário.
// NBR 6027:2012 §§4.1, 5.1–5.4, 5.7, 6.1–6.3; NBR 14724:2024 §§4.2.1.13, 5.2.3. Pre-textual headings stay out of this outline; all entry titles, including post-textual elements, share the margin after the widest section indicator.

#import "../../../common/components/font_family.typ": font_family_of_highlighted_text_state
#import "../../../common/components/heading.typ": format_content_of_heading, style_heading
#import "../../../common/template.typ": highlight_heading_with_larger_text_state
#import "../../components/heading.typ": include_pre_textual_list_heading
#import "../../components/page.typ": include_page_for_pre_textual_list

#let include_page_for_outline(
  title: "Sumário",
) = context {
  let font_family_of_highlighted_text = font_family_of_highlighted_text_state.get()
  let highlight_heading_with_larger_text = highlight_heading_with_larger_text_state.get()
  let font_size_of_active_text = text.size
  let line_leading_of_active_flow = par.leading
  let paragraph_spacing_of_active_flow = par.spacing

  set text(font: font_family_of_highlighted_text)

  let outlined_headings = query(heading).filter(
    heading_element => heading_element.outlined and heading_element.level <= 5,
  )

  let style_of_heading = heading_element => style_heading(
    highlight_heading_with_larger_text: highlight_heading_with_larger_text,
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

  // NBR 6027:2012 §5.2 recommends one shared title margin, not a progressively
  // indented hierarchy. Measure only the widest actual section indicator here;
  // Typst's outline still owns entry discovery, counters, links, pages and layout.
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

  // Typst's `indented` helper aligns wrapped continuation lines and its native
  // `fill` uses a fractional box, so leaders stay on the title's line.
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
        it.prefix().unwrap(),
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

  include_page_for_pre_textual_list([
    #include_pre_textual_list_heading(title)
    #outline(
      title: none,
      depth: 5,
      indent: 0pt,
    )
  ])
}

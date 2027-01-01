// # Headings. Títulos.

#import "../../common/components/validation.typ": require_boolean, require_content

#let pagebreak_before_primary_heading(
  it,
  print_on_both_sides: false,
) = context {
  require_content(it, "it")
  require_boolean(print_on_both_sides, "print_on_both_sides")

  // NBR 14724:2024 §5.2.2: primary sections start on a new page, or on an odd physical page for duplex printing.
  if it.level == 1 and it.outlined {
    if print_on_both_sides {
      pagebreak(weak: true, to: "odd")
    } else {
      pagebreak(weak: true)
    }
  }
}

// NBR 6024:2012 §4.1(h) and NBR 6027:2012 §6.1 define centered, unnumbered primary titles. The exact font scale is a Quati convention.
#let include_pre_textual_list_heading(title) = {
  require_content(title, "title")
  heading(
    level: 1,
    numbering: none,
    outlined: false,
    bookmarked: false,
  )[#title]
}

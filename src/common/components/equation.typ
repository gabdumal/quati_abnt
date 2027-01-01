// # Equation. Equação.
// NBR 14724:2024 §5.7.

#import "../style.typ": font_family_of_math_text
#import "validation.typ": fail_validation, require_content, require_font_family, require_one_of, require_relative_width

#let equation(
  body,
  placement: none,
  width: auto,
  font_family_of_math_text: font_family_of_math_text,
) = context {
  require_one_of(placement, "placement", (none, auto, top, bottom))
  require_relative_width(width, "width")
  require_content(body, "body")
  require_font_family(font_family_of_math_text, "font_family_of_math_text")

  set math.equation(numbering: "(1.1)")
  set text(font: font_family_of_math_text)

  let block_of_equation_for_output = align(
    center,
    // Keep the reusable equation block attached to the surrounding paragraph flow.
    block(
      above: auto,
      below: auto,
      sticky: true,
      width: width,
      align(start, body),
    ),
  )

  if placement == none {
    block_of_equation_for_output
  } else {
    let alignment_of_floating_equation = if placement == auto {
      auto
    } else if placement == top or placement == bottom {
      placement + center
    } else {
      fail_validation("placement", "expected one of none, auto, top, or bottom.")
    }
    place(
      alignment_of_floating_equation,
      float: true,
      block_of_equation_for_output,
    )
  }
}

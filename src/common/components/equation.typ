// # Equation. Equação.
// NBR 14724:2024 5.7

#import "../components/font_family.typ": font_family_for_math_text_state
#import "validation.typ": fail_argument, require_content, require_one_of, require_relative_width

#let equation(
  placement: none,
  width: auto,
  body,
) = context {
  require_one_of(placement, "placement", (none, auto, top, bottom))
  require_relative_width(width, "width")
  require_content(body, "body")

  set text(
    font: font_family_for_math_text_state.get(),
  )

  let equation_block = align(
    center,
    block(
      sticky: true,
      width: width,
      align(
        start,
        body,
      ),
    ),
  )

  if placement == none {
    equation_block
  } else {
    let alignment = if placement == auto {
      auto
    } else if (placement == top or placement == bottom) {
      placement + center
    } else {
      fail_argument("placement", "expected one of none, auto, top, or bottom.")
    }
    place(
      alignment,
      float: true,
      equation_block,
    )
  }
}

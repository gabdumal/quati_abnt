// # Equation. Equação.
// NBR 14724:2024 §5.7.

#import "../components/font_family.typ": font_family_of_math_text_state
#import "validation.typ": fail_validation, require_content, require_one_of, require_relative_width

#let equation(
  placement: none,
  width: auto,
  it,
) = context {
  require_one_of(placement, "placement", (none, auto, top, bottom))
  require_relative_width(width, "width")
  require_content(it, "it")

  set text(
    font: font_family_of_math_text_state.get(),
  )

  let block_of_equation_for_output = align(
    center,
    // Keep the reusable equation block attached to the surrounding paragraph flow.
    block(
      above: auto,
      below: auto,
      sticky: true,
      width: width,
      align(
        start,
        it,
      ),
    ),
  )

  if placement == none {
    block_of_equation_for_output
  } else {
    let alignment_of_floating_equation = if placement == auto {
      auto
    } else if (placement == top or placement == bottom) {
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

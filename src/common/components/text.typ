// # Text. Texto.

#import "validation.typ": require_content

#let capitalize_first_letter_of_string(body) = {
  let string_without_edge_whitespace = body.trim(at: start)
  let length_of_leading_whitespace = body.len() - string_without_edge_whitespace.len()
  if string_without_edge_whitespace.len() == 0 {
    (body, false)
  } else {
    (
      body.slice(0, length_of_leading_whitespace)
        + upper(string_without_edge_whitespace.at(0))
        + string_without_edge_whitespace.slice(1),
      true,
    )
  }
}

#let capitalize_first_letter_of_text(body) = {
  if type(body) == str {
    capitalize_first_letter_of_string(body)
  } else if type(body) == content {
    if body.func() == text and body.has("text") {
      let fields_of_text_element = body.fields()
      let value_of_text_element = fields_of_text_element.remove("text")
      let (text_with_capitalized_first_letter, first_character_was_capitalized) = capitalize_first_letter_of_string(
        value_of_text_element,
      )
      if first_character_was_capitalized {
        (text(text_with_capitalized_first_letter, ..fields_of_text_element), true)
      } else {
        (body, false)
      }
    } else if body.has("children") {
      let children_after_transformation = ()
      let first_character_was_capitalized = false
      for child in body.children {
        if first_character_was_capitalized {
          children_after_transformation += (child,)
        } else {
          let (child_after_transformation, child_first_character_was_capitalized) = capitalize_first_letter_of_text(
            child,
          )
          children_after_transformation += (child_after_transformation,)
          first_character_was_capitalized = child_first_character_was_capitalized
        }
      }
      (children_after_transformation.join(), first_character_was_capitalized)
    } else if body.has("body") {
      let (body_after_transformation, first_character_was_capitalized) = capitalize_first_letter_of_text(body.body)
      if first_character_was_capitalized {
        if body.func() == link {
          (link(body.dest)[#body_after_transformation], true)
        } else {
          let fields_of_text_element = body.fields()
          let _ = fields_of_text_element.remove("body")
          (body.func()(..fields_of_text_element)[#body_after_transformation], true)
        }
      } else {
        (body, false)
      }
    } else {
      (body, false)
    }
  } else {
    (body, false)
  }
}

#let capitalize_first_letter(body) = {
  require_content(body, "body")
  let (text_with_capitalized_first_letter, first_character_was_capitalized) = capitalize_first_letter_of_text(body)
  text_with_capitalized_first_letter
}

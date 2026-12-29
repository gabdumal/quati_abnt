// # Text. Texto.

#let capitalize_first_letter_of_string(it) = {
  let string_without_edge_whitespace = it.trim(at: start)
  let length_of_leading_whitespace = it.len() - string_without_edge_whitespace.len()
  if string_without_edge_whitespace.len() == 0 {
    (it, false)
  } else {
    (
      it.slice(0, length_of_leading_whitespace) + upper(string_without_edge_whitespace.at(0)) + string_without_edge_whitespace.slice(1),
      true,
    )
  }
}

#let capitalize_first_letter_of_text(it) = {
  if type(it) == str {
    capitalize_first_letter_of_string(it)
  } else if type(it) == content {
    if it.func() == text and it.has("text") {
      let fields_of_text_element = it.fields()
      let value_of_text_element = fields_of_text_element.remove("text")
      let (text_with_capitalized_first_letter, first_character_was_capitalized) = capitalize_first_letter_of_string(value_of_text_element)
      if first_character_was_capitalized {
        (text(text_with_capitalized_first_letter, ..fields_of_text_element), true)
      } else {
        (it, false)
      }
    } else if it.has("children") {
      let children_after_transformation = ()
      let first_character_was_capitalized = false
      for child in it.children {
        if first_character_was_capitalized {
          children_after_transformation += (child,)
        } else {
          let (child_after_transformation, child_first_character_was_capitalized) = capitalize_first_letter_of_text(child)
          children_after_transformation += (child_after_transformation,)
          first_character_was_capitalized = child_first_character_was_capitalized
        }
      }
      (children_after_transformation.join(), first_character_was_capitalized)
    } else if it.has("body") {
      let (body_after_transformation, first_character_was_capitalized) = capitalize_first_letter_of_text(it.body)
      if first_character_was_capitalized {
        if it.func() == link {
          (link(it.dest)[#body_after_transformation], true)
        } else {
          let fields_of_text_element = it.fields()
          let _ = fields_of_text_element.remove("body")
          (it.func()(..fields_of_text_element)[#body_after_transformation], true)
        }
      } else {
        (it, false)
      }
    } else {
      (it, false)
    }
  } else {
    (it, false)
  }
}

#let capitalize_first_letter_of_content(it) = {
  if type(it) not in (str, content) {
    panic(
      "Invalid argument `it`: expected a string or content, but received " + repr(type(it)) + ".",
    )
  }
  let (text_with_capitalized_first_letter, first_character_was_capitalized) = capitalize_first_letter_of_text(it)
  text_with_capitalized_first_letter
}

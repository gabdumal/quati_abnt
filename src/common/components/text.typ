// # Text. Texto.

#let capitalize_first_string(it) = {
  let trimmed = it.trim(at: start)
  let leading_whitespace = it.len() - trimmed.len()
  if trimmed.len() == 0 {
    (it, false)
  } else {
    (
      it.slice(0, leading_whitespace) + upper(trimmed.at(0)) + trimmed.slice(1),
      true,
    )
  }
}

#let capitalize_first_text(it) = {
  if type(it) == str {
    capitalize_first_string(it)
  } else if type(it) == content {
    if it.func() == text and it.has("text") {
      let fields = it.fields()
      let value = fields.remove("text")
      let (capitalized, did_capitalize) = capitalize_first_string(value)
      if did_capitalize {
        (text(capitalized, ..fields), true)
      } else {
        (it, false)
      }
    } else if it.has("children") {
      let updated_children = ()
      let has_capitalized = false
      for child in it.children {
        if has_capitalized {
          updated_children += (child,)
        } else {
          let (updated_child, did_capitalize) = capitalize_first_text(child)
          updated_children += (updated_child,)
          has_capitalized = did_capitalize
        }
      }
      (updated_children.join(), has_capitalized)
    } else if it.has("body") {
      let (updated_body, did_capitalize) = capitalize_first_text(it.body)
      if did_capitalize {
        if it.func() == link {
          (link(it.dest)[#updated_body], true)
        } else {
          let fields = it.fields()
          let _ = fields.remove("body")
          (it.func()(..fields)[#updated_body], true)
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

#let capitalize_first_letter(it) = {
  if type(it) not in (str, content) {
    panic(
      "Invalid argument `it`: expected a string or content, but received " + repr(type(it)) + ".",
    )
  }
  let (capitalized, did_capitalize) = capitalize_first_text(it)
  capitalized
}

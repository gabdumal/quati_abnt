// # API validation. Validação de API.
// Shared validation helpers for public quati-abnt functions. A required named
// argument uses `: none` in its signature because Typst requires a default for
// named arguments. The function must then reject `none` explicitly.
//
// These helpers are assertions: successful validation always returns `none`.
// Returning the validated value would leak strings/content into Typst's implicit
// block join when a helper is called as a standalone expression. That can corrupt
// a function's intended return value (for example, a language dictionary).

#let fail_validation(validation_path, reason) = panic(
  "Invalid argument `" + validation_path + "`: " + reason,
)

#let require_value(value, validation_path, expectation: "a value") = {
  if value == none {
    fail_validation(
      validation_path,
      "this argument is required; provide " + expectation + ".",
    )
  }
  none
}

#let require_type(value, validation_path, expected_type, expectation: none) = {
  require_value(
    value,
    validation_path,
    expectation: if expectation == none { "a value of type " + repr(expected_type) } else { expectation },
  )
  if type(value) != expected_type {
    fail_validation(
      validation_path,
      "expected type " + repr(expected_type) + ", but received " + repr(type(value)) + ".",
    )
  }
  none
}

#let require_dictionary(value, validation_path) = require_type(
  value,
  validation_path,
  dictionary,
  expectation: "a dictionary",
)

#let require_dictionary_fields(value, validation_path, required_fields, allowed_fields: none) = {
  require_dictionary(value, validation_path)
  for field in required_fields {
    if field not in value {
      fail_validation(validation_path, "missing required field `" + field + "`.")
    }
  }
  if allowed_fields != none {
    for field in value.keys() {
      if field not in allowed_fields {
        fail_validation(
          validation_path,
          "unknown field `"
            + str(field)
            + "`; supported fields are "
            + allowed_fields.map(field => "`" + field + "`").join(", ")
            + ".",
        )
      }
    }
  }
  none
}

#let require_one_of(value, validation_path, allowed_values) = {
  // `none` is a valid choice when it is explicitly listed (for example,
  // `placement: none`). Otherwise it is a missing required value.
  if value == none and none not in allowed_values {
    fail_validation(
      validation_path,
      "this argument is required; choose one of " + allowed_values.map(choice => repr(choice)).join(", ") + ".",
    )
  }
  if value not in allowed_values {
    fail_validation(
      validation_path,
      "expected one of " + allowed_values.map(choice => repr(choice)).join(", ") + ", but received " + repr(value) + ".",
    )
  }
  none
}

#let require_array(value, validation_path, allow_empty: true) = {
  require_type(value, validation_path, array, expectation: "an array")
  if not allow_empty and value.len() == 0 {
    fail_validation(validation_path, "provide at least one item; an empty array is not valid here.")
  }
  none
}

#let require_string(value, validation_path, allow_empty: false) = {
  require_type(value, validation_path, str, expectation: "a string")
  if not allow_empty and value.trim() == "" {
    fail_validation(validation_path, "provide a non-empty string.")
  }
  none
}

#let require_boolean(value, validation_path) = require_type(
  value,
  validation_path,
  bool,
  expectation: "true or false",
)

#let require_function(value, validation_path) = require_type(
  value,
  validation_path,
  function,
  expectation: "a function",
)

#let require_color(value, validation_path) = require_type(
  value,
  validation_path,
  color,
  expectation: "a Typst color",
)

#let require_paint(value, validation_path) = {
  require_value(value, validation_path, expectation: "a color, gradient, or tiling")
  if type(value) not in (color, gradient, tiling) {
    fail_validation(validation_path, "expected a color, gradient, or tiling, but received " + repr(type(value)) + ".")
  }
  none
}

#let require_dash_pattern(value, validation_path) = {
  if type(value) == str {
    require_one_of(
      value,
      validation_path,
      (
        "solid",
        "dotted",
        "densely-dotted",
        "loosely-dotted",
        "dashed",
        "densely-dashed",
        "loosely-dashed",
        "dash-dotted",
        "densely-dash-dotted",
        "loosely-dash-dotted",
      ),
    )
  } else if type(value) == array {
    require_array(value, validation_path)
    for index_of_dash_pattern_segment in range(value.len()) {
      let dash_pattern_segment = value.at(index_of_dash_pattern_segment)
      if type(dash_pattern_segment) == str {
        require_one_of(dash_pattern_segment, validation_path + "[" + str(index_of_dash_pattern_segment) + "]", ("dot",))
      } else if type(dash_pattern_segment) == length {
        if dash_pattern_segment < 0pt {
          fail_validation(validation_path + "[" + str(index_of_dash_pattern_segment) + "]", "dash lengths must not be negative.")
        }
      } else {
        fail_validation(validation_path + "[" + str(index_of_dash_pattern_segment) + "]", "expected a non-negative length or the string `dot`.")
      }
    }
  } else if type(value) == dictionary {
    require_dictionary_fields(
      value,
      validation_path,
      ("array",),
      allowed_fields: ("array", "phase"),
    )
    require_dash_pattern(value.array, validation_path + ".array")
    if "phase" in value and type(value.phase) != length {
      fail_validation(validation_path + ".phase", "expected a length, but received " + repr(type(value.phase)) + ".")
    }
  } else {
    fail_validation(validation_path, "expected a predefined dash pattern, a dash array, a dash dictionary, or `none`.")
  }
  none
}

#let require_stroke(value, validation_path) = {
  require_value(value, validation_path, expectation: "a stroke, color, length, gradient, tiling, or stroke dictionary")
  if type(value) in (stroke, color, length, gradient, tiling) {
    none
  } else if type(value) == dictionary {
    require_dictionary_fields(
      value,
      validation_path,
      (),
      allowed_fields: ("paint", "thickness", "cap", "join", "dash", "miter-limit"),
    )
    if "paint" in value and value.paint != auto {
      require_paint(value.paint, validation_path + ".paint")
    }
    if "thickness" in value and value.thickness != auto {
      if type(value.thickness) != length {
        fail_validation(
          validation_path + ".thickness",
          "expected `auto` or a length, but received " + repr(type(value.thickness)) + ".",
        )
      }
      if value.thickness < 0pt {
        fail_validation(validation_path + ".thickness", "stroke thickness must not be negative.")
      }
    }
    if "cap" in value and value.cap != auto {
      require_one_of(value.cap, validation_path + ".cap", ("butt", "round", "square"))
    }
    if "join" in value and value.join != auto {
      require_one_of(value.join, validation_path + ".join", ("miter", "round", "bevel"))
    }
    if "dash" in value and value.dash != none and value.dash != auto {
      require_dash_pattern(value.dash, validation_path + ".dash")
    }
    if "miter-limit" in value and value.at("miter-limit") != auto {
      if type(value.at("miter-limit")) not in (int, float) {
        fail_validation(
          validation_path + ".miter-limit",
          "expected `auto` or a number, but received " + repr(type(value.at("miter-limit"))) + ".",
        )
      }
      if value.at("miter-limit") <= 0 {
        fail_validation(validation_path + ".miter-limit", "miter limit must be greater than zero.")
      }
    }
    none
  } else {
    fail_validation(
      validation_path,
      "expected a Typst stroke, color, length, gradient, tiling, or stroke dictionary, but received "
        + repr(type(value))
        + ".",
    )
  }
}

#let require_optional_paint(value, validation_path) = {
  if value != none { require_paint(value, validation_path) }
  none
}

#let require_optional_stroke(value, validation_path) = {
  if value != none { require_stroke(value, validation_path) }
  none
}

#let require_relative_width(value, validation_path) = {
  require_value(value, validation_path, expectation: "auto or a positive relative width")
  if value != auto {
    if type(value) == length {
      if value <= 0pt {
        fail_validation(validation_path, "width must be greater than zero.")
      }
    } else if type(value) == ratio {
      if value <= 0% {
        fail_validation(validation_path, "width ratio must be greater than zero.")
      }
    } else if type(value) == relative {
      // A relative length is resolved against its containing layout. Its final
      // sign cannot be known here, but a value with no positive component is
      // unconditionally non-positive.
      if value.length <= 0pt and value.ratio <= 0% {
        fail_validation(validation_path, "relative width must have a positive length or ratio component.")
      }
    } else {
      fail_validation(
        validation_path,
        "expected auto, a length, a ratio, or a relative length, but received " + repr(type(value)) + ".",
      )
    }
  }
  none
}

#let require_text_size(value, validation_path) = {
  require_value(value, validation_path, expectation: "a positive length (for example, `12pt` or `1em`)")
  if type(value) != length {
    fail_validation(validation_path, "expected a length, but received " + repr(type(value)) + ".")
  }
  if value <= 0pt {
    fail_validation(validation_path, "text size must be greater than zero.")
  }
  none
}

#let require_font_family(value, validation_path) = {
  require_value(value, validation_path, expectation: "a font-family string or a non-empty array of font-family strings")
  if type(value) == str {
    require_string(value, validation_path)
  } else if type(value) == array {
    require_array(value, validation_path, allow_empty: false)
    for font_family_index in range(value.len()) {
      require_string(value.at(font_family_index), validation_path + "[" + str(font_family_index) + "]")
    }
  } else {
    fail_validation(
      validation_path,
      "expected a font-family string or an array of font-family strings, but received " + repr(type(value)) + ".",
    )
  }
  none
}

#let has_nonempty_content(value) = {
  if value == none {
    false
  } else if type(value) == str {
    value.trim() != ""
  } else if type(value) == content {
    if value.has("children") {
      value.children.any(child => has_nonempty_content(child))
    } else if value.has("text") {
      value.text.trim() != ""
    } else if value.has("body") {
      has_nonempty_content(value.body)
    } else {
      true
    }
  } else {
    false
  }
}

#let require_content(value, validation_path) = {
  require_value(value, validation_path, expectation: "non-empty content")
  if type(value) != content and type(value) != str {
    fail_validation(
      validation_path,
      "expected content or a string, but received " + repr(type(value)) + ".",
    )
  }
  if not has_nonempty_content(value) {
    fail_validation(validation_path, "provide non-empty content; an empty string or content block is not valid.")
  }
  none
}


#let require_optional_content(value, validation_path) = {
  if value != none { require_content(value, validation_path) }
  none
}

#let require_content_or_false(value, validation_path) = {
  if value != false { require_content(value, validation_path) }
  none
}

#let require_optional_one_of(value, validation_path, allowed_values) = {
  if value != none { require_one_of(value, validation_path, allowed_values) }
  none
}

#let require_label(value, validation_path) = require_type(
  value,
  validation_path,
  label,
  expectation: "a Typst label (for example, <citation-key>)",
)

#let require_label_or_none(value, validation_path) = {
  if value != none and type(value) != label {
    fail_validation(
      validation_path,
      "expected a Typst label or `none`, but received " + repr(type(value)) + ".",
    )
  }
  none
}

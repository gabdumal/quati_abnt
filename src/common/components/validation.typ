// # API validation. Validação de API.
// Shared validation helpers for public quati-abnt functions. A required named
// argument uses `: none` in its signature because Typst requires a default for
// named arguments. The function must then reject `none` explicitly.
//
// These helpers are assertions: successful validation always returns `none`.
// Returning the validated value would leak strings/content into Typst's implicit
// block join when a helper is called as a standalone expression. That can corrupt
// a function's intended return value (for example, a language dictionary).

#let fail_argument(argument_name, reason) = panic(
  "Invalid argument `" + argument_name + "`: " + reason,
)

#let require_value(value, argument_name, expectation: "a value") = {
  if value == none {
    fail_argument(
      argument_name,
      "this argument is required; provide " + expectation + ".",
    )
  }
  none
}

#let require_type(value, argument_name, expected_type, expectation: none) = {
  require_value(
    value,
    argument_name,
    expectation: if expectation == none { "a value of type " + repr(expected_type) } else { expectation },
  )
  if type(value) != expected_type {
    fail_argument(
      argument_name,
      "expected type " + repr(expected_type) + ", but received " + repr(type(value)) + ".",
    )
  }
  none
}

#let require_dictionary(value, argument_name) = require_type(
  value,
  argument_name,
  dictionary,
  expectation: "a dictionary",
)

#let require_array(value, argument_name, allow_empty: true) = {
  require_type(value, argument_name, array, expectation: "an array")
  if not allow_empty and value.len() == 0 {
    fail_argument(argument_name, "provide at least one item; an empty array is not valid here.")
  }
  none
}

#let require_string(value, argument_name, allow_empty: false) = {
  require_type(value, argument_name, str, expectation: "a string")
  if not allow_empty and value.trim() == "" {
    fail_argument(argument_name, "provide a non-empty string.")
  }
  none
}

#let require_boolean(value, argument_name) = require_type(
  value,
  argument_name,
  bool,
  expectation: "true or false",
)

#let require_function(value, argument_name) = require_type(
  value,
  argument_name,
  function,
  expectation: "a function",
)

#let require_color(value, argument_name) = require_type(
  value,
  argument_name,
  color,
  expectation: "a Typst color",
)

#let require_paint(value, argument_name) = {
  require_value(value, argument_name, expectation: "a color, gradient, or tiling")
  if type(value) not in (color, gradient, tiling) {
    fail_argument(argument_name, "expected a color, gradient, or tiling, but received " + repr(type(value)) + ".")
  }
  none
}

#let require_dash_pattern(value, argument_name) = {
  if type(value) == str {
    require_one_of(
      value,
      argument_name,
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
    require_array(value, argument_name)
    for index in range(value.len()) {
      let item = value.at(index)
      if type(item) == str {
        require_one_of(item, argument_name + "[" + str(index) + "]", ("dot",))
      } else if type(item) == length {
        if item < 0pt {
          fail_argument(argument_name + "[" + str(index) + "]", "dash lengths must not be negative.")
        }
      } else {
        fail_argument(argument_name + "[" + str(index) + "]", "expected a non-negative length or the string `dot`.")
      }
    }
  } else if type(value) == dictionary {
    require_dictionary_fields(
      value,
      argument_name,
      ("array",),
      allowed_fields: ("array", "phase"),
    )
    require_dash_pattern(value.array, argument_name + ".array")
    if "phase" in value and type(value.phase) != length {
      fail_argument(argument_name + ".phase", "expected a length, but received " + repr(type(value.phase)) + ".")
    }
  } else {
    fail_argument(argument_name, "expected a predefined dash pattern, a dash array, a dash dictionary, or `none`.")
  }
  none
}

#let require_stroke(value, argument_name) = {
  require_value(value, argument_name, expectation: "a stroke, color, length, gradient, tiling, or stroke dictionary")
  if type(value) in (stroke, color, length, gradient, tiling) {
    none
  } else if type(value) == dictionary {
    require_dictionary_fields(
      value,
      argument_name,
      (),
      allowed_fields: ("paint", "thickness", "cap", "join", "dash", "miter-limit"),
    )
    if "paint" in value and value.paint != auto {
      require_paint(value.paint, argument_name + ".paint")
    }
    if "thickness" in value and value.thickness != auto {
      if type(value.thickness) != length {
        fail_argument(
          argument_name + ".thickness",
          "expected `auto` or a length, but received " + repr(type(value.thickness)) + ".",
        )
      }
      if value.thickness < 0pt {
        fail_argument(argument_name + ".thickness", "stroke thickness must not be negative.")
      }
    }
    if "cap" in value and value.cap != auto {
      require_one_of(value.cap, argument_name + ".cap", ("butt", "round", "square"))
    }
    if "join" in value and value.join != auto {
      require_one_of(value.join, argument_name + ".join", ("miter", "round", "bevel"))
    }
    if "dash" in value and value.dash != none and value.dash != auto {
      require_dash_pattern(value.dash, argument_name + ".dash")
    }
    if "miter-limit" in value and value.at("miter-limit") != auto {
      if type(value.at("miter-limit")) not in (int, float) {
        fail_argument(
          argument_name + ".miter-limit",
          "expected `auto` or a number, but received " + repr(type(value.at("miter-limit"))) + ".",
        )
      }
      if value.at("miter-limit") <= 0 {
        fail_argument(argument_name + ".miter-limit", "miter limit must be greater than zero.")
      }
    }
    none
  } else {
    fail_argument(
      argument_name,
      "expected a Typst stroke, color, length, gradient, tiling, or stroke dictionary, but received "
        + repr(type(value))
        + ".",
    )
  }
}

#let require_optional_paint(value, argument_name) = {
  if value != none { require_paint(value, argument_name) }
  none
}

#let require_optional_stroke(value, argument_name) = {
  if value != none { require_stroke(value, argument_name) }
  none
}

#let require_relative_width(value, argument_name) = {
  require_value(value, argument_name, expectation: "auto or a positive relative width")
  if value != auto {
    if type(value) == length {
      if value <= 0pt {
        fail_argument(argument_name, "width must be greater than zero.")
      }
    } else if type(value) == ratio {
      if value <= 0% {
        fail_argument(argument_name, "width ratio must be greater than zero.")
      }
    } else if type(value) == relative {
      // A relative length is resolved against its containing layout. Its final
      // sign cannot be known here, but a value with no positive component is
      // unconditionally non-positive.
      if value.length <= 0pt and value.ratio <= 0% {
        fail_argument(argument_name, "relative width must have a positive length or ratio component.")
      }
    } else {
      fail_argument(
        argument_name,
        "expected auto, a length, a ratio, or a relative length, but received " + repr(type(value)) + ".",
      )
    }
  }
  none
}

#let require_text_size(value, argument_name) = {
  require_value(value, argument_name, expectation: "a positive length (for example, `12pt` or `1em`)")
  if type(value) != length {
    fail_argument(argument_name, "expected a length, but received " + repr(type(value)) + ".")
  }
  if value <= 0pt {
    fail_argument(argument_name, "text size must be greater than zero.")
  }
  none
}

#let require_font_family(value, argument_name) = {
  require_value(value, argument_name, expectation: "a font-family string or a non-empty array of font-family strings")
  if type(value) == str {
    require_string(value, argument_name)
  } else if type(value) == array {
    require_array(value, argument_name, allow_empty: false)
    for index in range(value.len()) {
      require_string(value.at(index), argument_name + "[" + str(index) + "]")
    }
  } else {
    fail_argument(
      argument_name,
      "expected a font-family string or an array of font-family strings, but received " + repr(type(value)) + ".",
    )
  }
  none
}

#let require_dictionary_fields(value, argument_name, fields, allowed_fields: none) = {
  require_dictionary(value, argument_name)
  for field in fields {
    if field not in value {
      fail_argument(argument_name, "missing required field `" + field + "`.")
    }
  }
  if allowed_fields != none {
    for field in value.keys() {
      if field not in allowed_fields {
        fail_argument(
          argument_name,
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

#let require_content(value, argument_name) = {
  require_value(value, argument_name, expectation: "non-empty content")
  if type(value) != content and type(value) != str {
    fail_argument(
      argument_name,
      "expected content or a string, but received " + repr(type(value)) + ".",
    )
  }
  if not has_nonempty_content(value) {
    fail_argument(argument_name, "provide non-empty content; an empty string or content block is not valid.")
  }
  none
}


#let require_optional_content(value, argument_name) = {
  if value != none { require_content(value, argument_name) }
  none
}

#let require_content_or_false(value, argument_name) = {
  if value != false { require_content(value, argument_name) }
  none
}

#let require_one_of(value, argument_name, choices) = {
  // `none` is a valid choice when it is explicitly listed (for example,
  // `placement: none`). Otherwise it is a missing required value.
  if value == none and none not in choices {
    fail_argument(
      argument_name,
      "this argument is required; choose one of " + choices.map(choice => repr(choice)).join(", ") + ".",
    )
  }
  if value not in choices {
    fail_argument(
      argument_name,
      "expected one of " + choices.map(choice => repr(choice)).join(", ") + ", but received " + repr(value) + ".",
    )
  }
  none
}

#let require_optional_one_of(value, argument_name, choices) = {
  if value != none { require_one_of(value, argument_name, choices) }
  none
}

#let require_label(value, argument_name) = require_type(
  value,
  argument_name,
  label,
  expectation: "a Typst label (for example, <citation-key>)",
)

#let require_label_or_none(value, argument_name) = {
  if value != none and type(value) != label {
    fail_argument(
      argument_name,
      "expected a Typst label or `none`, but received " + repr(type(value)) + ".",
    )
  }
  none
}

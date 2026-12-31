// # API validation. Validação de API.
// Small runtime guards for the public API. Typst functions do not declare parameter types, so required values use a `none` sentinel and are checked explicitly before the function uses them.

#let fail_validation(validation_path, reason) = panic(
  "Invalid argument `" + validation_path + "`: " + reason,
)

#let require_any_type(value, validation_path, expected_types, expectation) = {
  if value == none {
    fail_validation(
      validation_path,
      "this argument is required; provide " + expectation + ".",
    )
  }
  if type(value) not in expected_types {
    fail_validation(
      validation_path,
      "expected " + expectation + ", but received " + repr(type(value)) + ".",
    )
  }
  none
}

#let require_type(value, validation_path, expected_type, expectation: none) = require_any_type(
  value,
  validation_path,
  (expected_type,),
  if expectation == none { "type " + repr(expected_type) } else { expectation },
)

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
  if value == none and none not in allowed_values {
    fail_validation(
      validation_path,
      "this argument is required; choose one of " + allowed_values.map(choice => repr(choice)).join(", ") + ".",
    )
  }
  if value not in allowed_values {
    fail_validation(
      validation_path,
      "expected one of "
        + allowed_values.map(choice => repr(choice)).join(", ")
        + ", but received "
        + repr(value)
        + ".",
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

#let require_positive_integer(value, validation_path) = {
  require_type(value, validation_path, int, expectation: "a positive integer")
  if value < 1 {
    fail_validation(validation_path, "value must be greater than or equal to 1.")
  }
  none
}

#let require_positive_number(value, validation_path) = {
  require_any_type(value, validation_path, (int, float), "a positive number")
  if value <= 0 {
    fail_validation(validation_path, "value must be greater than zero.")
  }
  none
}

#let require_non_negative_number(value, validation_path) = {
  require_any_type(value, validation_path, (int, float), "a non-negative number")
  if value < 0 {
    fail_validation(validation_path, "value must not be negative.")
  }
  none
}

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

#let require_relative_width(value, validation_path) = {
  if value == none {
    fail_validation(validation_path, "this argument is required; provide auto or a positive relative width.")
  }
  if value != auto {
    if type(value) not in (length, ratio, relative) {
      fail_validation(
        validation_path,
        "expected auto, a length, a ratio, or a relative length, but received " + repr(type(value)) + ".",
      )
    }
    if type(value) == length and value <= 0pt {
      fail_validation(validation_path, "width must be greater than zero.")
    }
    if type(value) == ratio and value <= 0% {
      fail_validation(validation_path, "width ratio must be greater than zero.")
    }
    if type(value) == relative and value.length <= 0pt and value.ratio <= 0% {
      fail_validation(validation_path, "relative width must have a positive length or ratio component.")
    }
  }
  none
}

#let require_text_size(value, validation_path) = {
  require_type(
    value,
    validation_path,
    length,
    expectation: "a positive length (for example, `12pt` or `1em`)",
  )
  if value <= 0pt {
    fail_validation(validation_path, "text size must be greater than zero.")
  }
  none
}

#let require_non_negative_length(value, validation_path) = {
  require_type(value, validation_path, length, expectation: "a non-negative length")
  if value < 0pt {
    fail_validation(validation_path, "value must not be negative.")
  }
  none
}

#let require_font_family(value, validation_path) = {
  require_any_type(
    value,
    validation_path,
    (str, array),
    "a font-family string or an array of font-family strings",
  )
  if type(value) == str {
    require_string(value, validation_path)
  } else {
    require_array(value, validation_path, allow_empty: false)
    for font_family_index in range(value.len()) {
      require_string(value.at(font_family_index), validation_path + "[" + str(font_family_index) + "]")
    }
  }
  none
}

// Content validation checks only the accepted Typst value types. It does not inspect a content tree to decide whether its rendered result is empty.
#let require_content(value, validation_path) = require_any_type(
  value,
  validation_path,
  (content, str),
  "content or a string",
)

#let require_optional_content(value, validation_path) = {
  if value != none { require_content(value, validation_path) }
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

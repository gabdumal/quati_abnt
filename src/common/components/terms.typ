// # Terms. Termos.

#import "validation.typ": (
  fail_validation, require_array, require_boolean, require_content, require_dictionary_fields, require_one_of,
  require_string,
)

#let term_from_list(
  capitalize: false,
  field: "short",
  plural: false,
  entries: none,
  key: none,
) = {
  if key == none {
    fail_validation("key", "this argument is required; provide a non-empty string or a Typst label.")
  } else if type(key) == str {
    require_string(key, "key")
  } else if type(key) != label {
    fail_validation(
      "key",
      "expected a non-empty string or a Typst label, but received " + repr(type(key)) + ".",
    )
  }
  require_array(entries, "entries", allow_empty: false)
  require_boolean(capitalize, "capitalize")
  require_boolean(plural, "plural")
  require_one_of(field, "field", ("short", "long", "custom"))

  let supported_field_names = (
    "key",
    "short",
    "short_capitalized",
    "plural",
    "plural_capitalized",
    "long",
    "long_plural",
    "custom",
  )
  let matching_term_entry = none
  let matching_term_index = none
  for entry_index in range(entries.len()) {
    let candidate_term_entry = entries.at(entry_index)
    let validation_path_of_entry = "entries[" + str(entry_index) + "]"
    require_dictionary_fields(
      candidate_term_entry,
      validation_path_of_entry,
      ("key",),
      allowed_fields: supported_field_names,
    )
    if type(candidate_term_entry.key) == str {
      require_string(candidate_term_entry.key, validation_path_of_entry + ".key")
    } else if type(candidate_term_entry.key) != label {
      fail_validation(
        validation_path_of_entry + ".key",
        "expected a non-empty string or a Typst label, but received " + repr(type(candidate_term_entry.key)) + ".",
      )
    }
    let term_entry_without_none_fields = candidate_term_entry.filter(field_value => field_value != none)
    for candidate_field_name in supported_field_names {
      if candidate_field_name != "key" and candidate_field_name in term_entry_without_none_fields {
        require_content(term_entry_without_none_fields.at(candidate_field_name), validation_path_of_entry + "." + candidate_field_name)
      }
    }
    if candidate_term_entry.key == key {
      if matching_term_entry != none {
        fail_validation(
          "entries",
          "duplicate term key "
            + repr(key)
            + " occurs at indices "
            + str(matching_term_index)
            + " and "
            + str(entry_index)
            + ".",
        )
      }
      matching_term_entry = term_entry_without_none_fields
      matching_term_index = entry_index
    }
  }

  if matching_term_entry == none {
    fail_validation("key", "no term with key " + repr(key) + " exists in `entries`.")
  }

  let resolved_term_content = if field == "short" {
    if capitalize {
      if plural {
        matching_term_entry.at("plural_capitalized", default: matching_term_entry.at("short_capitalized", default: none))
      } else {
        matching_term_entry.at("short_capitalized", default: matching_term_entry.at("short", default: none))
      }
    } else if plural {
      matching_term_entry.at("plural", default: matching_term_entry.at("short", default: none))
    } else {
      matching_term_entry.at("short", default: none)
    }
  } else if field == "long" {
    if plural {
      matching_term_entry.at("long_plural", default: matching_term_entry.at("long", default: none))
    } else {
      matching_term_entry.at("long", default: none)
    }
  } else {
    matching_term_entry.at("custom", default: none)
  }

  if resolved_term_content == none {
    fail_validation(
      "entries[" + str(matching_term_index) + "]",
      "field `" + field + "` is not defined for the requested capitalization and plurality.",
    )
  }
  require_content(resolved_term_content, "entries[" + str(matching_term_index) + "]." + field)
  resolved_term_content
}

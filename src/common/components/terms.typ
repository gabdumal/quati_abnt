// # Terms. Termos.

#import "validation.typ": (
  fail_argument, require_array, require_boolean, require_content, require_dictionary_fields, require_one_of,
  require_string,
)

#let get_term_in_list(
  capitalize: false,
  field: "short",
  plural: false,
  terms_entries: none,
  term_key: none,
) = {
  if term_key == none {
    fail_argument("term_key", "this argument is required; provide a non-empty string or a Typst label.")
  } else if type(term_key) == str {
    require_string(term_key, "term_key")
  } else if type(term_key) != label {
    fail_argument(
      "term_key",
      "expected a non-empty string or a Typst label, but received " + repr(type(term_key)) + ".",
    )
  }
  require_array(terms_entries, "terms_entries", allow_empty: false)
  require_boolean(capitalize, "capitalize")
  require_boolean(plural, "plural")
  require_one_of(field, "field", ("short", "long", "custom"))

  let supported_fields = (
    "key",
    "short",
    "short_capitalized",
    "plural",
    "plural_capitalized",
    "long",
    "long_plural",
    "custom",
  )
  let matching_entry = none
  let matching_index = none
  for index in range(terms_entries.len()) {
    let entry = terms_entries.at(index)
    let description = "terms_entries[" + str(index) + "]"
    require_dictionary_fields(
      entry,
      description,
      ("key",),
      allowed_fields: supported_fields,
    )
    if type(entry.key) == str {
      require_string(entry.key, description + ".key")
    } else if type(entry.key) != label {
      fail_argument(
        description + ".key",
        "expected a non-empty string or a Typst label, but received " + repr(type(entry.key)) + ".",
      )
    }
    let normalized_entry = entry.filter(value => value != none)
    for candidate_field in supported_fields {
      if candidate_field != "key" and candidate_field in normalized_entry {
        require_content(normalized_entry.at(candidate_field), description + "." + candidate_field)
      }
    }
    if entry.key == term_key {
      if matching_entry != none {
        fail_argument(
          "terms_entries",
          "duplicate term key "
            + repr(term_key)
            + " occurs at indices "
            + str(matching_index)
            + " and "
            + str(index)
            + ".",
        )
      }
      matching_entry = normalized_entry
      matching_index = index
    }
  }

  if matching_entry == none {
    fail_argument("term_key", "no term with key " + repr(term_key) + " exists in `terms_entries`.")
  }

  let value = if field == "short" {
    if capitalize {
      if plural {
        matching_entry.at("plural_capitalized", default: matching_entry.at("short_capitalized", default: none))
      } else {
        matching_entry.at("short_capitalized", default: matching_entry.at("short", default: none))
      }
    } else if plural {
      matching_entry.at("plural", default: matching_entry.at("short", default: none))
    } else {
      matching_entry.at("short", default: none)
    }
  } else if field == "long" {
    if plural {
      matching_entry.at("long_plural", default: matching_entry.at("long", default: none))
    } else {
      matching_entry.at("long", default: none)
    }
  } else {
    matching_entry.at("custom", default: none)
  }

  if value == none {
    fail_argument(
      "terms_entries[" + str(matching_index) + "]",
      "field `" + field + "` is not defined for the requested capitalization and plurality.",
    )
  }
  require_content(value, "terms_entries[" + str(matching_index) + "]." + field)
  value
}

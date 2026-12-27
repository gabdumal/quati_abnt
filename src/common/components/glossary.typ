// # Glossary. Glossário.
// NBR 14724:2024 4.2.1.11, 4.2.1.12, 4.2.3.2

#import "../packages.typ": glossarium
#import "validation.typ": (
  require_array, require_boolean, require_content, require_dictionary_fields, require_function,
  require_optional_content, require_string,
)

// Validate the public subset of Glossarium's entry schema and remove `none`
// sentinels from optional fields before forwarding entries to the dependency.
// `custom` is intentionally opaque: Glossarium permits any value there.
#let prepare_glossary_entries(
  entries: none,
  argument_name: "entries",
) = {
  require_string(argument_name, "argument_name")
  require_array(entries, argument_name, allow_empty: false)
  entries
    .enumerate()
    .map(((index, entry)) => {
      let description = argument_name + "[" + str(index) + "]"
      require_dictionary_fields(
        entry,
        description,
        ("key",),
        allowed_fields: ("key", "short", "long", "plural", "longplural", "custom", "description", "group"),
      )
      require_string(entry.key, description + ".key")
      for field in ("short", "long", "plural", "longplural", "description") {
        if field in entry { require_optional_content(entry.at(field), description + "." + field) }
      }
      if "group" in entry and entry.group != none {
        require_string(entry.group, description + ".group")
      }
      // Glossarium interprets an absent optional field as its default; passing
      // `none` as a present field bypasses that default, so strip sentinels here.
      entry.filter(value => value != none)
    })
}

#let include_glossary(
  disable_back_references: true,
  invisible: false,
  print_gloss: none,
  outlined: true,
  element_title: "Glossário",
  entries: none,
) = context {
  let prepared_entries = prepare_glossary_entries(entries: entries)
  require_boolean(disable_back_references, "disable_back_references")
  require_boolean(invisible, "invisible")
  require_boolean(outlined, "outlined")
  require_content(element_title, "element_title")
  if print_gloss != none { require_function(print_gloss, "print_gloss") }

  let arguments = (
    deduplicate-back-references: true,
    description-separator: ". ",
    disable-back-references: disable_back_references,
    invisible: invisible,
  )

  let print_glossary = if (print_gloss == none) {
    () => glossarium.print-glossary(
      ..arguments,
      prepared_entries,
    )
  } else {
    () => glossarium.print-glossary(
      ..arguments,
      user-print-gloss: print_gloss,
      prepared_entries,
    )
  }

  if (invisible == false) {
    set heading(
      numbering: none,
      outlined: outlined,
    )
    heading(level: 1, element_title)
    print_glossary()
  } else {
    print_glossary()
  }
}

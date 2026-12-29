// # Glossary. Glossário.
// NBR 14724:2024 4.2.3.2

#import "../packages.typ": glossarium
#import "validation.typ": (
  require_array, require_boolean, require_content, require_dictionary_fields, require_function,
  require_optional_content, require_string,
)

// Validate Glossarium's public entry fields and omit `none` sentinels before forwarding.
// The validation path identifies the source collection in diagnostics because this adapter
// is shared by the glossary, abbreviation, and symbol collections.
// `custom` remains opaque because Glossarium accepts any value there.
// Glossarium 0.5.10 sorts entries by `key` and has no separate sort-key field;
// use the displayed term as `key` when that is necessary for the required alphabetical order.
#let prepare_entries_for_glossary(
  entries: none,
  validation_path: "entries",
) = {
  require_string(validation_path, "validation_path")
  require_array(entries, validation_path, allow_empty: false)
  entries
    .enumerate()
    .map(((entry_index, glossary_entry)) => {
      let validation_path_of_entry = validation_path + "[" + str(entry_index) + "]"
      require_dictionary_fields(
        glossary_entry,
        validation_path_of_entry,
        ("key",),
        allowed_fields: ("key", "short", "long", "plural", "longplural", "custom", "description", "group"),
      )
      require_string(glossary_entry.key, validation_path_of_entry + ".key")
      for field_name in ("short", "long", "plural", "longplural", "description") {
        if field_name in glossary_entry {
          require_optional_content(glossary_entry.at(field_name), validation_path_of_entry + "." + field_name)
        }
      }
      if "group" in glossary_entry and glossary_entry.group != none {
        require_string(glossary_entry.group, validation_path_of_entry + ".group")
      }
      // Glossarium interprets an absent optional field as its default; passing
      // `none` as a present field bypasses that default, so strip sentinels here.
      glossary_entry.filter(field_value => field_value != none)
    })
}

#let include_glossary(
  disable_back_references: true,
  invisible: false,
  printer_for_entries: none,
  outline: true,
  title: "Glossário",
  entries: none,
) = context {
  let entries_for_glossarium = prepare_entries_for_glossary(entries: entries)
  require_boolean(disable_back_references, "disable_back_references")
  require_boolean(invisible, "invisible")
  require_boolean(outline, "outline")
  require_content(title, "title")
  if printer_for_entries != none { require_function(printer_for_entries, "printer_for_entries") }

  let options_for_glossarium = (
    deduplicate-back-references: true,
    description-separator: ". ",
    disable-back-references: disable_back_references,
    invisible: invisible,
  )

  let render_glossary = if (printer_for_entries == none) {
    () => glossarium.print-glossary(
      ..options_for_glossarium,
      entries_for_glossarium,
    )
  } else {
    () => glossarium.print-glossary(
      ..options_for_glossarium,
      user-print-gloss: printer_for_entries,
      entries_for_glossarium,
    )
  }

  if (invisible == false) {
    set heading(
      numbering: none,
      outlined: outline,
    )
    heading(level: 1, title)
    render_glossary()
  } else {
    render_glossary()
  }
}

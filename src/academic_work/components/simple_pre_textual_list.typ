// # Simple pre-textual lists. Listas pré-textuais simples.
// NBR 14724:2024 §§4.2.1.11–12: abbreviations are alphabetical; symbols follow first appearance. The standard examples use an em dash between each label and meaning but do not prescribe its horizontal alignment. Quati aligns the dash column to the right as a typographic convention.

#import "../../common/packages.typ": glossarium
#import "../../common/components/validation.typ": require_array, require_boolean, require_content
#import "heading.typ": include_pre_textual_list_heading
#import "page.typ": include_page_for_pre_textual_list

#let include_simple_pre_textual_list(
  entries,
  title: none,
  invisible: false,
  print_on_both_sides: false,
) = context {
  require_array(entries, "entries")
  require_content(title, "title")
  require_boolean(invisible, "invisible")
  require_boolean(print_on_both_sides, "print_on_both_sides")

  // Glossarium creates the labels used by @key references when its glossary is printed.
  // The visible list below has a profile-specific layout, so print the same entries invisibly.
  let glossary_entries_for_labels = glossarium.print-glossary(
    entries,
    invisible: true,
  )

  if invisible {
    // Preserve the public page API: invisible lists register Glossarium entries without creating a visible page.
    glossary_entries_for_labels
  } else {
    let used_entries = entries.filter(
      entry => glossarium.count-refs(entry.key) > 0,
    )

    if used_entries.len() > 0 {
      let cells_of_list = used_entries
        .map(entry => (
          entry.short,
          sym.dash.em,
          entry.long,
        ))
        .flatten()

      include_page_for_pre_textual_list(
        [
          #glossary_entries_for_labels
          #set par(first-line-indent: 0pt)
          #include_pre_textual_list_heading(title)
          #grid(
            columns: (auto, 1.2em, 1fr),
            column-gutter: 0.25em,
            row-gutter: par.spacing,
            align: (left + top, right + top, left + top),
            ..cells_of_list,
          )
        ],
        print_on_both_sides: print_on_both_sides,
      )
    } else {
      glossary_entries_for_labels
    }
  }
}

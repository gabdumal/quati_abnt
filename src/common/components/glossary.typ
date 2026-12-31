// # Glossary. Glossário.
// NBR 14724:2024 §4.2.3.2 requires alphabetical order and illustrates a colon. The standard does not state a mandatory separator; Quati uses a period as an editorial convention.

#import "../packages.typ": glossarium
#import "validation.typ": require_array, require_boolean, require_content

#let include_glossary(
  entries,
  disable_back_references: true,
  invisible: false,
  outline: true,
  title: "Glossário",
) = context {
  require_array(entries, "entries", allow_empty: false)
  require_boolean(disable_back_references, "disable_back_references")
  require_boolean(invisible, "invisible")
  require_boolean(outline, "outline")
  require_content(title, "title")

  // Disable numbering for the main glossary title and Glossarium's native group headings.
  set heading(
    numbering: none,
    outlined: outline,
  )
  if (invisible == false) {
    heading(level: 1, title)
  }

  glossarium.print-glossary(
    entries,
    disable-back-references: disable_back_references,
    invisible: invisible,
    description-separator: ". ",
  )
}

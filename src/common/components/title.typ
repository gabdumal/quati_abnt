// # Title. Título do trabalho.

#import "document_metadata.typ": with_language

// Render a simple title body. `main_title` is intentionally reserved for the
// actual work title; structural-element headings use `element_title`.
#let print_title(
  main_title: "Título do trabalho",
  subtitle: none,
  with_weight: true,
) = {
  let weight = if with_weight { "bold" } else { "regular" }
  set text(weight: weight)
  [#main_title#if subtitle != none [: #text(weight: "regular")[#subtitle]]]
}

// A title entry is one language-specific title from document_metadata. Its
// `text` and optional `subtitle` are rendered together under that language.
#let get_title_content(title_entry) = with_language(
  title_entry.language,
  [
    #title_entry.text
    #if title_entry.subtitle != none [: #title_entry.subtitle]
  ],
)

#let print_title_entry(
  title_entry,
  with_weight: true,
) = {
  set text(weight: if with_weight { "bold" } else { "regular" })
  get_title_content(title_entry)
}

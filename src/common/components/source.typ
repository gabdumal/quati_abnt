// # Source. Fonte.
// NBR 14724:2024 §5.8, NBR 14724:2024 §5.9.

#import "validation.typ": require_boolean, require_content

#let source_for_author_created_content(
  year: auto,
  capitalize: false,
  metadata_year: none,
) = {
  // NBR 14724:2024 §§5.8–5.9: identify the source of illustrations and tables. Appending the metadata year is a Quati convention.
  require_boolean(capitalize, "capitalize")

  if year == auto {
    if metadata_year != none { require_content(metadata_year, "metadata_year") }
  } else if year != none {
    require_content(year, "year")
  }
  let resolved_year = if year == auto { metadata_year } else { year }

  [#if capitalize { "E" } else { "e" }laboração própria#if resolved_year != none { [ (#resolved_year)] }]
}

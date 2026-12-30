// # Source. Fonte.
// NBR 14724:2024 §5.8, NBR 14724:2024 §5.9.

#import "validation.typ": require_boolean

#let source_for_author_created_content(
  capitalize_label: false,
) = {
  // NBR 14724:2024 §5.8–5.9: author-created illustrations/tables identify their source as `elaboração própria` or equivalent.
  require_boolean(capitalize_label, "capitalize_label")

  [#if capitalize_label { "E" } else { "e" }laboração própria]
}

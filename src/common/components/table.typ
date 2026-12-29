// # Tables. Tabelas.
// NBR 14724:2024 5.9; IBGE, Normas de apresentação tabular (1993), 4.3.1–4.3.4.

#import "validation.typ": require_boolean, require_content

#let format_table_for_document(
  body: none,
  internal_vertical_rules: false,
) = {
  require_content(body, "body")
  require_boolean(internal_vertical_rules, "internal_vertical_rules")

  // IBGE 1993 4.3.1: at least three horizontal rules distinguish the top, header, and bottom.
  // The row-bottom rule also separates body rows; its 0.5 pt weight is a project convention.
  // The 1 pt top/header weights are likewise project conventions, not values prescribed by IBGE.
  set table(stroke: (x, y) => (
    top: if y == 0 { 1pt } else { 0pt },
    bottom: if y == 0 { 1pt } else { 0.5pt },
    // IBGE 1993 4.3.2–4.3.3: use internal vertical rules only when needed; never draw outer vertical edges.
    left: if internal_vertical_rules and x > 0 { 0.5pt } else { 0pt },
  ))

  // IBGE 1993 4.4 requires a header, but does not require bold; bold is a project convention.
  show table.cell.where(y: 0): strong

  // NBR 14724:2024 5.1–5.2: table cells retain the body text size and leading.
  // Only table sources and legends are smaller and single-spaced; add them after the table.
  // No column alignment is inferred: set it for the actual data type in the table definition.
  body
}

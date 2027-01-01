// # Tables. Tabelas.
// NBR 14724:2024 §5.9; IBGE, Normas de apresentação tabular (1993), §4.3.1–4.3.4.

#import "validation.typ": require_boolean, require_content

#let format_table(
  body,
  internal_vertical_rules: false,
) = {
  require_content(body, "body")
  require_boolean(internal_vertical_rules, "internal_vertical_rules")

  // IBGE 1993 §4.3.1: horizontal rules distinguish the top, header, and bottom. Quati's exact rule weights are project conventions.
  set table(stroke: (x, y) => (
    top: if y == 0 { 1pt } else { 0pt },
    bottom: if y == 0 { 1pt } else { 0.5pt },
    // IBGE 1993 §§4.3.2–4.3.3: use internal vertical rules only when needed; omit outer vertical edges.
    left: if internal_vertical_rules and x > 0 { 0.5pt } else { 0pt },
  ))

  // IBGE 1993 §4.4 requires a header; bold header text is a project convention.
  show table.cell.where(y: 0): strong

  // NBR 14724:2024 §§5.1–5.2 and 5.9: retain body typography in cells; use smaller, single-spaced text for sources and legends. Column alignment remains data-specific.
  body
}

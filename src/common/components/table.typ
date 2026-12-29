// # Tables. Tabelas.
// NBR 14724:2024 5.9, IBGE Apresentação tabular 1993

#import "../style.typ": font_size_of_smaller_text, line_leading_of_smaller_text
#import "validation.typ": require_content

#let format_table_for_document(body: none) = {
  require_content(body, "body")

  // IBGE Apresentação tabular 1993 4.3.3
  // Tables should not have vertical lines
  // Tables should have horizontal lines only around header and at bottom of the table
  set table(stroke: (x, y) => (
    top: if y <= 1 { 1pt } else { 0pt },
    bottom: 1pt,
  ))

  // Table header should be bold
  show table.cell.where(y: 0): strong

  // The first column should be left-aligned, and the following columns should be right-aligned
  set table(
    align: (x, y) => {
      if y == 0 {
        center + horizon
      } else if x == 0 {
        left + horizon
      } else {
        right + horizon
      }
    },
  )

  // The content of a table should be in a smaller font size
  set text(
    size: font_size_of_smaller_text,
  )
  set par(
    leading: line_leading_of_smaller_text,
    spacing: line_leading_of_smaller_text,
  )
  body
}

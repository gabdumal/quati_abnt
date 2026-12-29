// # Footnotes. Notas de rodapé.
// NBR 10520:2023 8, 8.2; NBR 14724:2024 5.2.1

#import "../common/style.typ": font_size_for_smaller_text, simple_leading_for_smaller_text
#import "../common/components/validation.typ": require_content


// Typst 0.15.1 applies an additional 0.85em text-size scale to each footnote entry, so we need to compensate for that.
#let typst_footnote_entry_text_scale = 0.85


// ## Configuration. Configuração.
#let configure() = doc => {
  require_content(doc, "doc")

  set footnote.entry(
    gap: 0.5em,
    clearance: 1em,
    indent: 1em,
    separator: line(length: 5cm),
  )

  show footnote.entry: set text(
    size: font_size_for_smaller_text / typst_footnote_entry_text_scale,
  )
  show footnote.entry: set par(
    first-line-indent: 0pt,
    leading: simple_leading_for_smaller_text,
    spacing: 0pt,
  )

  doc
}

// # Footnotes. Notas de rodapé.
// NBR 14724:2024 5.2.1

#import "../common/style.typ": (
  font_size_for_smaller_text, simple_leading_for_smaller_text, simple_spacing_for_smaller_text,
)
#import "../common/components/validation.typ": require_content


// Typst 0.15.1 applies `text(size: 0.85em)` to every footnote entry in `FootnoteEntry::show_set`.
// This module compensates for that built-in scale before applying the shared smaller-text size relative to the document flow.
#let typst_footnote_entry_text_scale = 0.85


// ## Configuration. Configuração.
#let configure() = doc => {
  require_content(doc, "doc")

  set footnote.entry(
    gap: simple_leading_for_smaller_text,
    clearance: simple_spacing_for_smaller_text,
    separator: line(length: 5cm),
    indent: 0em,
  )

  show footnote.entry: it => context {
    let number = numbering(
      it.note.numbering,
      ..counter(footnote).at(it.note.location()),
    )
    let prefix = link(it.note.location(), number)
    let footnote_block = block(
      inset: (left: it.indent),
      grid(
        columns: (auto, 1fr),
        gutter: 0.25em,
        prefix, it.note.body,
      ),
    )

    // Typst has already reduced footnote-entry text to 0.85em relative to the containing flow.
    // Divide out that built-in reduction before applying the shared smaller-text factor, or the two reductions would compound.
    set text(
      size: font_size_for_smaller_text / typst_footnote_entry_text_scale,
    )
    footnote_block
  }

  doc
}

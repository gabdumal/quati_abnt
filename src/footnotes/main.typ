// # Footnotes. Notas de rodapé.
// NBR 10520:2023 8, 8.2; NBR 14724:2024 5.2.1

#import "../common/style.typ": (
  font_size_for_smaller_text, simple_leading_for_smaller_text, simple_spacing_for_smaller_text,
)
#import "../common/components/validation.typ": require_boolean, require_content


// Typst 0.15.1 applies `text(size: 0.85em)` to every footnote entry in `FootnoteEntry::show_set`.
// This module compensates for that built-in scale before applying the shared smaller-text size relative to the document flow.
#let typst_footnote_entry_text_scale = 0.85
#let restart_numbering_at_first_level_heading_state = state(
  "quati_abnt_restart_explanatory_note_numbering_at_first_level_heading",
  false,
)


// ## Configuration. Configuração.
#let configure(
  restart_numbering_at_first_level_heading: false,
) = doc => {
  require_content(doc, "doc")
  require_boolean(
    restart_numbering_at_first_level_heading,
    "restart_numbering_at_first_level_heading",
  )

  let numbering_configuration = restart_numbering_at_first_level_heading_state.update(
    restart_numbering_at_first_level_heading,
  )

  set footnote.entry(
    gap: 0pt,
    clearance: simple_spacing_for_smaller_text,
    separator: line(length: 5cm),
    indent: 0em,
  )

  show footnote.entry: it => context {
    let number = numbering(
      it.note.numbering,
      ..counter(footnote).at(it.note.location()),
    )
    let prefix = super(link(it.note.location(), number))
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
    set par(
      first-line-indent: 0pt,
      leading: simple_leading_for_smaller_text,
      spacing: 0pt,
    )
    footnote_block
  }

  numbering_configuration
  doc
}

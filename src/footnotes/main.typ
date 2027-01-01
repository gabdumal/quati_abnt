// # Footnotes. Notas de rodapé.
// NBR 10520:2023 §§8 and 8.2; NBR 14724:2024 §5.2.1. Quati keeps explanatory-note numbering continuous; it does not implement the chapter/part restart recommended by §8.2.

#import "../common/style.typ": (
  font_size_of_smaller_text, line_leading_of_simple_text, paragraph_spacing_of_simple_text,
)
#import "../common/components/validation.typ": require_content


// Typst 0.15.1 applies an additional 0.85em text-size scale to each footnote entry, so we need to compensate for that.
#let font_scale_of_typst_footnote_entry = 0.85
#let compensated_font_size_of_footnote_entry = (
  font_size_of_smaller_text / font_scale_of_typst_footnote_entry
)


// ## Configuration. Configuração.
#let configure() = {
  let apply_footnotes = doc => {
    require_content(doc, "doc")

    set footnote.entry(
      // NBR 14724:2024 §5.2.1: keep notes single-spaced without an extra blank line between entries.
      gap: paragraph_spacing_of_simple_text,
      indent: 0pt,
      // NBR 14724:2024 §5.2.1: the separator is 5 cm long and starts at the left margin.
      separator: line(length: 5cm),
    )

    show footnote: it => {
      set super(typographic: false)
      // Project convention: a weak 0.1 em gap keeps the marker distinct without breaking it. Uses the line joiner, so the number does not break into the next line.
      h(0.1em, weak: true) + [\u{2060}] + it
    }

    // Keep Typst's native footnote counter continuous; Quati does not restart it at headings.
    show footnote.entry: it => context {
      let location_of_footnote_call = it.note.location()
      let content_of_footnote_number = numbering(it.note.numbering, ..counter(footnote).at(location_of_footnote_call))
      let footnote_marker = super(
        typographic: false,
        // Project convention: the call and return markers are scaled relative to the active text.
        size: 0.8em,
        baseline: -0.3em,
        content_of_footnote_number,
      )

      set text(size: compensated_font_size_of_footnote_entry)
      let gap_of_footnote_marker = 0.2em

      // Each entry is a two-column grid: the auto track fits the marker, and the 1fr track wraps the note with continuation lines aligned to its text.
      set par(
        first-line-indent: 0pt,
        leading: line_leading_of_simple_text,
        spacing: paragraph_spacing_of_simple_text,
      )
      grid(
        columns: (auto, 1fr),
        rows: 1,
        column-gutter: gap_of_footnote_marker,
        align: top,
        [#link(location_of_footnote_call)[#footnote_marker]], it.note.body,
      )
    }

    doc
  }

  (
    apply: apply_footnotes,
  )
}

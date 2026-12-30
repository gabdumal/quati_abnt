// # Footnotes. Notas de rodapé.
// NBR 10520:2023 8 and 8.2; NBR 14724:2024 5.2.1.
// Package contract: explanatory-note numbering remains continuous across headings and pages.
// NBR 10520:2023 8.2 recommends restarting by chapter or part; Quati does not implement that behavior.

#import "../common/style.typ": (
  font_size_of_smaller_text, gap_between_footnote_entries_by_default,
  line_leading_of_smaller_text, paragraph_spacing_of_smaller_text,
)
#import "../common/components/validation.typ": require_content


// Typst 0.15.1 applies an additional 0.85em text-size scale to each footnote entry, so we need to compensate for that.
#let font_scale_of_typst_footnote_entry = 0.85
#let compensated_font_size_of_footnote_entry = (
  font_size_of_smaller_text / font_scale_of_typst_footnote_entry
)


// ## Configuration. Configuração.
#let configure() = doc => {
  require_content(doc, "doc")

  set footnote.entry(
    // Project convention: `gap` separates entries independently of their internal line spacing.
    gap: gap_between_footnote_entries_by_default,
    // Project convention: keep 1 em between the separator and the first entry.
    clearance: 1em,
    indent: 0pt,
    // NBR 14724:2024 5.2.1: 5 cm separator from the left margin.
    separator: line(length: 5cm),
  )

  show footnote: it => {
    set super(typographic: false)
    // Uses the line joiner, so the number does not break into the next line.
    // Project convention: a weak 0.1 em gap keeps the marker distinct without breaking it.
    h(0.1em, weak: true) + [\u{2060}] + it
  }

  // Do not reset counter(footnote) at heading boundaries: continuous numbering is an explicit package constraint.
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
    let width_of_footnote_marker = measure(footnote_marker).width
    let gap_of_footnote_marker = 0.2em

    // Each entry must be its own paragraph; otherwise consecutive notes can merge into a single paragraph and overlap in the footnote area.
    par(
      first-line-indent: 0pt,
      hanging-indent: width_of_footnote_marker + gap_of_footnote_marker,
      leading: line_leading_of_smaller_text,
      spacing: paragraph_spacing_of_smaller_text,
    )[
      #link(location_of_footnote_call)[#footnote_marker]
      #h(gap_of_footnote_marker, weak: true)
      #it.note.body
    ]
  }

  doc
}

// # Footnotes. Notas de rodapé.
// NBR 10520:2023 8, 8.2; NBR 14724:2024 5.2.1

#import "../common/style.typ": font_size_of_smaller_text, line_leading_of_smaller_text
#import "../common/components/validation.typ": require_content


// Typst 0.15.1 applies an additional 0.85em text-size scale to each footnote entry, so we need to compensate for that.
#let font_scale_of_typst_footnote_entry = 0.85
#let font_size_of_footnote_entry_before_typst_scaling = (
  font_size_of_smaller_text / font_scale_of_typst_footnote_entry
)


// ## Configuration. Configuração.
#let configure() = doc => {
  require_content(doc, "doc")

  set footnote.entry(
    gap: line_leading_of_smaller_text,
    clearance: 1em,
    indent: 0pt,
    separator: line(length: 20%),
  )

  show footnote: it => {
    set super(typographic: false)
    // Uses the line joiner, so the number does not break into the next line.
    h(0.1em, weak: true) + [\u{2060}] + it
  }

  show footnote.entry: it => context {
    let location_of_footnote_call = it.note.location()
    let content_of_footnote_number = numbering(it.note.numbering, ..counter(footnote).at(location_of_footnote_call))
    let marker_of_footnote_in_superscript = super(
      typographic: false,
      size: 0.8em,
      baseline: -0.3em,
      content_of_footnote_number,
    )

    set text(size: font_size_of_footnote_entry_before_typst_scaling)
    let width_of_footnote_marker = measure(marker_of_footnote_in_superscript).width
    let gap_of_footnote_marker = 0.2em

    // Each entry must be its own paragraph; otherwise consecutive notes can merge into a single paragraph and overlap in the footnote area.
    par(
      first-line-indent: 0pt,
      hanging-indent: width_of_footnote_marker + gap_of_footnote_marker,
      leading: line_leading_of_smaller_text,
      spacing: 0pt,
    )[
      #link(location_of_footnote_call)[#marker_of_footnote_in_superscript]
      #h(gap_of_footnote_marker, weak: true)
      #it.note.body
    ]
  }

  doc
}

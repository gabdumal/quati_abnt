// # Footnotes. Notas de rodapé.
// NBR 10520:2023 8, 8.2; NBR 14724:2024 5.2.1

#import "../common/style.typ": font_size_for_smaller_text, simple_leading_for_smaller_text
#import "../common/components/validation.typ": require_content


// Typst 0.15.1 applies an additional 0.85em text-size scale to each footnote entry, so we need to compensate for that.
#let typst_footnote_entry_text_scale = 0.85
#let compensated_font_size = font_size_for_smaller_text / typst_footnote_entry_text_scale


// ## Configuration. Configuração.
#let configure() = doc => {
  require_content(doc, "doc")

  set footnote.entry(
    gap: simple_leading_for_smaller_text,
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
    let location = it.note.location()
    let number = numbering(it.note.numbering, ..counter(footnote).at(location))
    let superscript_number = super(
      typographic: false,
      size: 0.8em,
      baseline: -0.3em,
      number,
    )

    set text(size: compensated_font_size)
    let marker_width = measure(superscript_number).width
    let marker_gap = 0.2em

    // Each entry must be its own paragraph; otherwise consecutive notes can merge into a single paragraph and overlap in the footnote area.
    par(
      first-line-indent: 0pt,
      hanging-indent: marker_width + marker_gap,
      leading: simple_leading_for_smaller_text,
      spacing: 0pt,
    )[
      #link(location)[#superscript_number]
      #h(marker_gap, weak: true)
      #it.note.body
    ]
  }

  doc
}

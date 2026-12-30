// # Bibliography. Referências.
// NBR 6023:2025 §6; NBR 14724:2024 §4.2.3.1.

#import "../common/components/validation.typ": require_content, require_label, require_optional_content
#import "../common/style.typ": font_size_of_common_text, line_leading_of_common_text, paragraph_spacing_of_common_text

// NBR 6023:2025 §6.3 and NBR 14724:2024 §5.2 require one blank simple-spaced line between references. Typst 0.15.1 does not map CSL `entry-spacing` to layout, so use one nominal simple line height (font size plus line leading) as the paragraph gap.
#let paragraph_spacing_of_reference_entries = font_size_of_common_text + line_leading_of_common_text

#let format_bibliography(
  it,
) = {
  require_content(it, "it")

  set par(
    leading: line_leading_of_common_text,
    spacing: paragraph_spacing_of_reference_entries,
    justify: false,
    first-line-indent: 0pt,
  )

  // Typst renders each bibliography entry as a block; its default block margins take precedence over `par.spacing`. Make entry blocks inherit the paragraph gap.
  show block: set block(above: auto, below: auto)

  // Keep the bibliography title on the ordinary simple rhythm, including its block margins.
  show heading: it => {
    set block(above: auto, below: auto)
    set par(
      leading: line_leading_of_common_text,
      spacing: paragraph_spacing_of_common_text,
    )
    it
  }

  it
}


// ## Configuration. Configuração.
#let configure(
  title: "Referências",
) = {
  require_content(title, "title")

  // ### Document transformation. Transformação do documento.
  let apply_bibliography_to_document = doc => {
    require_content(doc, "doc")

    set bibliography(
      style: "bibliography_style.csl",
      title: title,
    )
    show bibliography: it => format_bibliography(it)

    doc
  }

  // ### Prose citation. Citação em prosa.
  // NBR 10520:2023 §6.1.
  let cite_in_prose = (
    key,
    supplement: none,
    title_of_authorless_citation: none,
  ) => {
    require_label(key, "key")
    require_optional_content(supplement, "supplement")
    require_optional_content(title_of_authorless_citation, "title_of_authorless_citation")

    let generated_citation = cite(
      key,
      form: "prose",
      supplement: supplement,
      style: "bibliography_style_prose.csl",
    )

    // Hayagriva 0.10.1 renders prose citations through an author-only path, which bypasses CSL substitutes for authorless entries (issue #536). NBR 10520:2023 §6.1.1.4 uses the title as the in-text entry element; allow callers to supply it explicitly before the parenthesized date.
    if title_of_authorless_citation == none {
      generated_citation
    } else {
      let narrative_citation_title = if type(title_of_authorless_citation) == str {
        text(title_of_authorless_citation)
      } else {
        title_of_authorless_citation
      }
      narrative_citation_title + [ ] + generated_citation
    }
  }

  (apply_bibliography_to_document, cite_in_prose)
}

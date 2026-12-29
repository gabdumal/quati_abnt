// # Bibliography. Referências.
// NBR 6023:2025, seção 6; NBR 14724:2024, seção 4.2.3.1.

#import "../common/components/validation.typ": require_content, require_label, require_optional_content

#let format_bibliography(
  it,
) = {
  require_content(it, "it")

  set par(
    leading: 0.5em, // NBR 6023:2025, seção 6.3.
    spacing: 1em, // Uma linha simples em branco entre entradas.
    justify: false,
    first-line-indent: 0pt,
  )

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
  // NBR 10520:2023, seção 6.1.
  let cite_in_prose = (
    key,
    supplement_of_citation: none,
    title_of_authorless_citation: none,
  ) => {
    require_label(key, "key")
    require_optional_content(supplement_of_citation, "supplement_of_citation")
    require_optional_content(title_of_authorless_citation, "title_of_authorless_citation")

    let generated_citation = cite(
      key,
      form: "prose",
      supplement: supplement_of_citation,
      style: "bibliography_style_prose.csl",
    )

    // Hayagriva 0.10.1 renders prose citations through an author-only path,
    // which bypasses CSL substitutes for authorless entries (issue #536).
    // NBR 10520:2023 §6.1.1.4 uses the title as the in-text entry element;
    // allow callers to supply it explicitly before the parenthesized date.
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

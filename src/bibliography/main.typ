// # Bibliography. Referências.
// NBR 6023:2025 §6; NBR 14724:2024 §4.2.3.1.

#import "../common/components/validation.typ": require_content, require_label, require_optional_content

// ## Configuration. Configuração.
#let configure(
  title: "Referências",
) = {
  require_content(title, "title")

  // ### Document transformation. Transformação do documento.
  let apply_bibliography = doc => {
    require_content(doc, "doc")

    set bibliography(
      style: "bibliography_style.csl",
      title: none,
    )

    // Render the title as an independent, unnumbered level-one heading.
    // The common template scopes reference spacing to the bibliography element; emitting the heading beside it keeps the profile's heading margins out of the reference-list rhythm.
    show bibliography: it => {
      heading(
        level: 1,
        title,
      )
      it
    }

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

  (
    apply: apply_bibliography,
    components: (
      cite_in_prose: cite_in_prose,
    ),
  )
}

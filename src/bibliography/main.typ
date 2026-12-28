// # Bibliography. Referências.
// NBR 6023:2025, seção 6; NBR 14724:2024, seção 4.2.3.1.

#import "../common/components/validation.typ": require_content, require_label, require_optional_content

#let format_bibliography(
  body,
) = {
  require_content(body, "body")

  set par(
    leading: 0.5em, // NBR 6023:2025, seção 6.3.
    spacing: 1em, // Uma linha simples em branco entre entradas.
    justify: false,
    first-line-indent: 0pt,
  )

  body
}


// ## Configuration. Configuração.
#let configure(
  element_title: "Referências",
) = {
  require_content(element_title, "element_title")

  // ### Document transformation. Transformação do documento.
  let apply_bibliography = doc => {
    require_content(doc, "doc")

    set bibliography(
      style: "bibliography_style.csl",
      title: element_title,
    )
    show bibliography: it => format_bibliography(it)

    doc
  }

  // ### Prose citation. Citação em prosa.
  // NBR 10520:2023, seção 6.1.
  let cite_prose = (
    key,
    supplement: none,
    authorless_title: none,
  ) => {
    require_label(key, "key")
    require_optional_content(supplement, "supplement")
    require_optional_content(authorless_title, "authorless_title")

    let citation = cite(
      key,
      form: "prose",
      supplement: supplement,
      style: "bibliography_style_prose.csl",
    )

    // Hayagriva 0.10.1 renders prose citations through an author-only path,
    // which bypasses CSL substitutes for authorless entries (issue #536).
    // NBR 10520:2023 §6.1.1.4 uses the title as the in-text entry element;
    // allow callers to supply it explicitly before the parenthesized date.
    if authorless_title == none {
      citation
    } else {
      let title = if type(authorless_title) == str {
        text(authorless_title)
      } else {
        authorless_title
      }
      title + [ ] + citation
    }
  }

  (apply_bibliography, cite_prose)
}

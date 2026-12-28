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
  ) => {
    require_label(key, "key")
    require_optional_content(supplement, "supplement")

    cite(
      key,
      form: "prose",
      supplement: supplement,
      style: "bibliography_style_prose.csl",
    )
  }

  (apply_bibliography, cite_prose)
}

// # Bibliography. Referências.
// NBR 6023:2025 6, NBR 14724:2024 4.2.3.1


#let format_bibliography(body) = {
  set par(
    // NBR 6023:2025 6.3.
    // Leading of 1 must be used for bibliography. It is implemented as half em above and half em below.
    leading: 0.5em,
    // NBR 6023:2025 6.3: one blank simple-spaced line between entries.
    spacing: 1em,
    justify: false,
    first-line-indent: 0pt,
  )
  body
}


// ## Prose citation. Citação em prosa.
// NBR 10520:2023.
// Esta função usa um estilo CSL dedicado que formata os autores com vírgulas e "e" antes do último (ex.: Silva, Souza e Oliveira), adequado ao corpo do texto.
#let cite_prose(
  supplement: none,
  key,
) = {
  cite(
    form: "prose",
    supplement: supplement,
    style: "bibliography_style_prose.csl",
    key,
  )
}


// ## Template. Modelo.
#let template(
  doc,
  element_title: "Referências",
) = {
  set bibliography(
    // The bibliography should be formatted according to the ABNT style.
    // `element_title` is quati-abnt's public name for the visible heading;
    // `title` is the native Typst argument.
    style: "bibliography_style.csl",
    title: element_title,
  )
  show bibliography: it => format_bibliography(it)

  doc
}

// # Bibliography. Referências.
// NBR 6023:2025 6, NBR 14724:2024 4.2.3.1

#import "../common/components/validation.typ": (
  require_content, require_label, require_optional_content,
)

#let format_bibliography(body: none) = {
  require_content(body, "body")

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
  key,
  supplement: none,
) = {
  // Match Typst's native `cite` API: its required positional key is a single label.
  // Citation keys written with `@key` or `<key>` are represented by Typst labels.
  require_label(key, "key")
  require_optional_content(supplement, "supplement")

  cite(
    key,
    form: "prose",
    supplement: supplement,
    style: "bibliography_style_prose.csl",
  )
}


// ## Template. Modelo.
#let template(
  doc,
  element_title: "Referências",
) = {
  require_content(doc, "doc")
  require_content(element_title, "element_title")

  set bibliography(
    // The bibliography should be formatted according to the ABNT style.
    // `element_title` is quati-abnt's public name for the visible heading;
    // `title` is the native Typst argument.
    style: "bibliography_style.csl",
    title: element_title,
  )
  show bibliography: it => format_bibliography(body: it)

  doc
}

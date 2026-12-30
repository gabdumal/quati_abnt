// # Internal vertical table rules. Traços verticais internos em tabelas.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")

#quati-abnt.common.components.format_table_for_document(
  internal_vertical_rules: true,
  body: [
    #table(
      columns: 3,
      table.header([Ano], [Região], [Quantidade]),
      [2024], [Norte], [12],
      [2025], [Sul], [18],
    )
  ],
)

#set text(size: 11pt)
Fonte: elaboração própria.

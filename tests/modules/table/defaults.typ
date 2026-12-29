// # Default table formatting. Formatação padrão de tabelas.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")

#quati-abnt.common.components.format_table_for_document(
  body: [
    #table(
      columns: 2,
      table.header([Ano], [Quantidade]),
      [2024], [12],
      [2025], [18],
    )
  ],
)

#set text(size: 11pt)
Fonte: elaboração própria.

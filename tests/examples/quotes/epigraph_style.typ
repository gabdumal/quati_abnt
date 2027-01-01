// # Epigraph Formatting Options. Opções de formatação de epígrafes.

#import "@preview/quati-abnt:0.3.0" as quati-abnt
#import "../../../template/academic_work/data/data.typ": metadata_of_document

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")
#let quati_abnt_quotes = quati-abnt.quotes.configure()
#show: quati_abnt_quotes.apply

#let article_template = quati-abnt.academic_work.configure(metadata: metadata_of_document)
#let include_epigraph = article_template.components.include_epigraph

= Formatação de Epígrafes

O componente de epígrafe do perfil de trabalho acadêmico reutiliza o formatador
de citações e permite configurar seu recuo e tamanho de fonte.

#v(1fr)

#include_epigraph(
  indentation: true,
  smaller_font: false,
  quote(
    block: true,
    attribution: [Autor da citação.],
  )[
    Um trecho apresentado como epígrafe.
    Este exemplo mantém o recuo à esquerda,
    mas conserva o tamanho de fonte do texto ao redor.
  ],
)

#v(1fr)

#include_epigraph(
  indentation: false,
  smaller_font: true,
  quote(
    block: true,
    attribution: [Outra autoria.],
  )[
    Um segundo exemplo de epígrafe, sem recuo à esquerda e com tipografia menor.
  ],
)

#v(1fr)

#include_epigraph(
  indentation: true,
  smaller_font: true,
  quote(
    block: true,
    attribution: [Outra autoria.],
  )[
    Um terceiro exemplo de epígrafe, com recuo à esquerda e com tipografia menor.
  ],
)

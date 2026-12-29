// # Opções de Formatação de Epígrafes. Exemplos em português.
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")

= Formatação de Epígrafes

O componente de epígrafe do perfil de trabalho acadêmico reutiliza o formatador
de citações e permite configurar seu recuo e tamanho de fonte.

#quati-abnt.academic_work.components.include_epigraph(
  indent: true,
  smaller_text: false,
)[
  Um trecho apresentado como epígrafe. Este exemplo mantém o recuo à esquerda,
  mas conserva o tamanho de fonte do texto ao redor.
]

#quati-abnt.academic_work.components.include_epigraph(
  indent: false,
  smaller_text: true,
)[
  Um segundo exemplo de epígrafe, sem recuo à esquerda e com tipografia menor.
]

// # Citation and Reference Authorship Rules. Regras de autoria nas citações e na lista de referências.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let quati_abnt_bibliography = quati-abnt.bibliography.configure()
#show: quati_abnt_bibliography.apply
#let cite_in_prose = quati_abnt_bibliography.components.cite_in_prose

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")

= Abreviação nas citações e autoria completa nas referências

Citação entre parênteses com três autores (todos os nomes): #cite(<nogueira:2023:obra_três_autores>).

Citação em forma narrativa com três autores (todos os nomes): #cite_in_prose(<nogueira:2023:obra_três_autores>).

Citação entre parênteses com quatro autores (primeiro autor seguido de *et al.*): #cite(<almeida:2023:obra_coletiva>).

Citação em forma narrativa com quatro autores (primeiro autor seguido de *et al.*): #cite_in_prose(
  <almeida:2023:obra_coletiva>,
).

= Mesmo sobrenome e mesmo ano de publicação

As duas obras têm quatro autores e apresentam Silva como primeiro autor.
A forma esperada segundo a ABNT distingue as citações pelas iniciais dos prenomes,
enquanto a lista de referências deve apresentar os quatro autores.
O Typst 0.15.1, que incorpora o Hayagriva 0.10.1, tem um defeito conhecido que
pode abreviar indevidamente a autoria dessas referências.
Consulte
`docs/modules/README.md#bibliography`.

Citação entre parênteses da obra de Alice: #cite(<silva:2023:pesquisa_alice>).

Citação entre parênteses da obra de Bruno: #cite(<silva:2023:pesquisa_bruno>).

Citação em forma narrativa da obra de Alice: #cite_in_prose(<silva:2023:pesquisa_alice>).

Citação em forma narrativa da obra de Bruno: #cite_in_prose(<silva:2023:pesquisa_bruno>).

= Mesmo autor e mesmo ano de publicação

Obras diferentes de um mesmo autor, publicadas em 2023, devem receber letras
após o ano nas citações e nas referências.

Citação entre parênteses da primeira obra: #cite(<ramos:2023:primeira_obra>).

Citação entre parênteses da segunda obra: #cite(<ramos:2023:segunda_obra>).

Citação em forma narrativa da primeira obra: #cite_in_prose(<ramos:2023:primeira_obra>).

Citação em forma narrativa da segunda obra: #cite_in_prose(<ramos:2023:segunda_obra>).

#bibliography("../../fixtures/bibliography/citation_author_rules.bib")

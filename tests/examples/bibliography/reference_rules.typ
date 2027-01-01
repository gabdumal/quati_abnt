// Bibliography review document for the first implemented models of ABNT NBR 6023:2025.
// The current BibLaTeX records are synthetic, not transcriptions of the
// examples printed in the standard.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let quati_abnt_bibliography = quati-abnt.bibliography.configure()
#show: quati_abnt_bibliography.apply

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")

= Referências — primeira tranche da ABNT NBR 6023:2025

Os registros abaixo são dados sintéticos em BibLaTeX. O usuário fornece os
metadados; o CSL seleciona e ordena os elementos que estão disponíveis e que
pertencem ao modelo documental. Elementos complementares são tratados por
registro, sem aplicar a exigência de uniformidade da seção 6.8.

== 7.1.1 — Livro e/ou folheto

Livro com autoria, tradutor, edição, extensão, ISBN e DOI:
#cite(<book_basic>).

Livro com quatro autores: #cite(<book_four_authors>).

Livro com indicação de volume: #cite(<book_volume>).

Livro sem indicação de autoria. O primeiro vocábulo e o artigo subsequente já
estão em maiúsculas no dado sintético, pois CSL 1.0.2 não transforma exatamente
as duas primeiras palavras: #cite(<book_without_author>).

Local e editora não informados: #cite(<book_missing_publication_data>).
Somente o local não informado: #cite(<book_missing_place>).
Somente a editora não informada: #cite(<book_missing_publisher>).
O CSL aplica os substitutos previstos nos itens 8.4.4 e 8.5.5.

== 7.2.1 e 7.2.2 — Monografia em meio eletrônico

Livro eletrônico com descrição do suporte, sem URL: #cite(<book_electronic_support>).

Livro eletrônico com URL e data de acesso: #cite(<book_online>).
URL sem data de acesso disponível: #cite(<book_online_without_access_date>).

== 7.1.2 — Trabalho acadêmico

Dissertação com instituição, local, ano e extensão. A entrada BibLaTeX fornece
uma única data, que não é duplicada como se fossem, separadamente, ano de
depósito e data de defesa: #cite(<academic_thesis>).

Trabalho acadêmico sem local informado: #cite(<academic_thesis_missing_place>).

== 7.3 — Parte de monografia

Parte de obra organizada, com editores do contêiner: #cite(<chapter_in_edited_book>).

Parte de obra com autoria própria no contêiner: #cite(<chapter_in_book_by_author>).

Parte de obra com organizadores: #cite(<chapter_in_organized_book>).

== 7.4 — Parte de monografia em meio eletrônico

Parte eletrônica com DOI, URL e data de acesso: #cite(<chapter_online>).

== 7.7.5 e 7.7.6 — Artigo de publicação periódica

Artigo com periódico, volume, número e paginação: #cite(<journal_article>).

Artigo eletrônico com DOI, URL e data de acesso:
#cite(<journal_article_electronic>).

== 7.20 — Documento de acesso exclusivo em meio eletrônico

Registro de recurso eletrônico com versão, descrição e informações de acesso:
#cite(<online_resource>).

== Modelos ainda não implementados

Eventos e contribuições em anais, publicações periódicas no todo, jornais,
correspondência, documentos jurídicos, patentes, documentos audiovisuais,
iconográficos, cartográficos, tridimensionais e demais modelos da seção 7
permanecem fora desta primeira tranche. Suas limitações de representação no
Hayagriva estão documentadas em `docs/bibliography.md`.

#bibliography("../../fixtures/bibliography/reference_rules.bib")

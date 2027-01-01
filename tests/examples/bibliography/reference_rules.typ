w// # Reference Rules — ABNT NBR 6023:2025. Regras de referências — ABNT NBR 6023:2025.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let quati_abnt_bibliography = quati-abnt.bibliography.configure()
#show: quati_abnt_bibliography.apply

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")

= Exemplos de referências conforme a ABNT NBR 6023:2025

Este arquivo reúne registros didáticos para testar os principais elementos da
lista de referências.
Os registros são mantidos em YAML no formato nativo do
Hayagriva, que permite representar a relação entre um item e a publicação que
o contém (por exemplo, artigo e periódico, ou capítulo e livro).

A norma determina alinhamento à margem esquerda, espaçamento simples e uma
linha em branco entre referências.
Os perfis do template aplicam esse ritmo à
lista.
O destaque tipográfico do título deve ser uniforme ao longo do documento;
este estilo usa negrito para títulos de obras com autoria ou responsabilidade.
Quando a entrada começa pelo título por ausência de autoria/responsabilidade,
o título não recebe negrito e o primeiro vocábulo deve vir em maiúsculas no
próprio metadado, como em “GUIA de preservação...”.

== Livros e responsabilidade autoral

Livro com autoria individual: #cite(<book_basic>).

Livro com quatro autores: #cite(<book_four_authors>).
A lista de referências
mostra todos os quatro autores, seguindo a recomendação da edição de 2025.

Livro sem autoria indicada: #cite(<book_without_author>).

== Capítulo e artigo de periódico

Capítulo de livro organizado: #cite(<chapter_in_edited_book>).

Artigo de periódico com volume, número, páginas e ISSN: #cite(<journal_article>).

Artigo eletrônico com DOI, URL, data de acesso, e-localização e suplemento:
#cite(<journal_article_electronic>).

Referência da coleção de periódico, com ISSN como elemento complementar:
#cite(<periodical_collection>).

== Trabalhos acadêmicos e recursos online

Tese disponibilizada online: #cite(<academic_thesis>).

Recurso disponível na internet: #cite(<online_resource>).

== Evento, legislação e jurisprudência

Anais de evento, com o registro de anais ligado ao evento para recuperar nome,
edição, ano e cidade de realização:
#cite(<conference_event>).

Legislação disponibilizada online: #cite(<legislation>).

Decisão judicial com data de julgamento indicada em nota: #cite(<court_decision>).

#bibliography("../../fixtures/bibliography/reference_rules.yml")

// ABNT NBR 6023:2025 — examples in the first implementation tranche.
// The records adapt the structure and metadata roles of the numbered examples
// in the standard; identifying content is illustrative rather than a verbatim
// reproduction of the standard's protected example text.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let quati_abnt_bibliography = quati-abnt.bibliography.configure()
#show: quati_abnt_bibliography.apply

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")

= Referências — exemplos da ABNT NBR 6023:2025

Este documento reúne registros BibLaTeX adaptados estruturalmente dos exemplos
numerados nas subseções implementadas nesta tranche.
A quantidade de casos e
a distinção entre elementos essenciais e complementares seguem a organização
da norma; os dados identificadores foram substituídos por dados demonstrativos.

Cada registro é independente.
O Quati utiliza os elementos que o usuário
informou e que o modelo documental e a conversão Hayagriva disponibilizam.
O Quati não escolhe nem exige que o usuário preencha os mesmos elementos
complementares em todas as referências.

== 7.1.1 — Livro e/ou folheto

Exemplo 1 — elementos essenciais:

#cite(form: "full", <s7111_ex01_essenciais>)

Exemplo 1 — elementos complementares:

#cite(form: "full", <s7111_ex01_complementares>)

Exemplo 2 — elementos essenciais:

#cite(form: "full", <s7111_ex02_essenciais>)

Exemplo 2 — elementos complementares:

#cite(form: "full", <s7111_ex02_complementares>)

Exemplo 3 — elementos essenciais:

#cite(form: "full", <s7111_ex03_essenciais>)

Exemplo 3 — elementos complementares:

#cite(form: "full", <s7111_ex03_complementares>)

== 7.1.2 — Trabalho acadêmico

Exemplo 1 — tese:

#cite(form: "full", <s7112_ex01>)

Exemplo 2 — trabalho de conclusão de curso:

#cite(form: "full", <s7112_ex02>)

Exemplo 3 — elementos essenciais:

#cite(form: "full", <s7112_ex03_essenciais>)

Exemplo 3 — elementos complementares:

#cite(form: "full", <s7112_ex03_complementares>)

== 7.2.1 — Monografia no todo em meio eletrônico

Exemplo 1 — suporte em CD-ROM:

#cite(form: "full", <s721_ex01_cdrom>)

Exemplo 2 — e-book:

#cite(form: "full", <s721_ex02_ebook>)

== 7.2.2 — Monografia no todo disponível online

Exemplo 1 — elementos essenciais:

#cite(form: "full", <s722_ex01_essenciais>)

Exemplo 1 — elementos complementares:

#cite(form: "full", <s722_ex01_complementares>)

Exemplo 2 — dissertação disponível online:

#cite(form: "full", <s722_ex02>)

Exemplo 3 — obra online sem local de publicação:

#cite(form: "full", <s722_ex03>)

Exemplo 4 — monografia de autoria institucional:

#cite(form: "full", <s722_ex04>)

Exemplo 5 — obra em língua estrangeira:

#cite(form: "full", <s722_ex05>)

Exemplo 6 — elementos complementares:

#cite(form: "full", <s722_ex06_complementares>)

== 7.3 — Parte de monografia

Exemplo 1 — parte em obra de autoria própria:

#cite(form: "full", <s73_ex01>)

Exemplo 2 — parte de trabalho acadêmico:

#cite(form: "full", <s73_ex02>)

Exemplo 3 — parte em obra organizada:

#cite(form: "full", <s73_ex03>)

Exemplo 4 — volume, capítulo e paginação:

#cite(form: "full", <s73_ex04_complementares>)

== 7.4 — Parte de monografia em meio eletrônico

Exemplo 1 — parte de obra institucional disponível online:

#cite(form: "full", <s74_ex01>)

== 7.7.5 — Artigo, seção e/ou matéria de publicação periódica

Exemplo 1 — artigo breve em periódico:

#cite(form: "full", <s775_ex01>)

Exemplo 2 — artigo com múltiplos autores e suplemento:

#cite(form: "full", <s775_ex02>)

Exemplo 3 — matéria com volume, número e paginação:

#cite(form: "full", <s775_ex03>)

Exemplo 4 — fascículo/intervalo de publicação:

#cite(form: "full", <s775_ex04>)

Exemplo 5 — matéria com data completa e edição:

#cite(form: "full", <s775_ex05>)

Exemplo 6 — elementos complementares e entrevistadores:

#cite(form: "full", <s775_ex06_complementares>)

Exemplo 7 — volume e tomo:

#cite(form: "full", <s775_ex07>)

Exemplo 8 — artigo em revista institucional:

#cite(form: "full", <s775_ex08>)

== 7.7.6 — Artigo, seção e/ou matéria de publicação periódica em meio eletrônico

Exemplo 1 — artigo em CD-ROM:

#cite(form: "full", <s776_ex01_cdrom>)

Exemplo 2 — matéria online:

#cite(form: "full", <s776_ex02_online>)

Exemplo 3 — artigo online:

#cite(form: "full", <s776_ex03_online>)

Exemplo 4 — matéria online em revista de informática:

#cite(form: "full", <s776_ex04_online>)

== 7.20 — Documento de acesso exclusivo em meio eletrônico

Exemplo 1 — programa de computador em CD-ROM:

#cite(form: "full", <s720_ex01>)

Exemplo 2 — documento em disquetes e software:

#cite(form: "full", <s720_ex02_complementares>)

Exemplo 3 — jogo eletrônico:

#cite(form: "full", <s720_ex03>)

Exemplo 4 — publicação em rede social:

#cite(form: "full", <s720_ex04>)

Exemplo 5 — lista de discussão:

#cite(form: "full", <s720_ex05_complementares>)

Exemplo 6 — página institucional em rede social:

#cite(form: "full", <s720_ex06>)

#bibliography("reference_rules.bib")

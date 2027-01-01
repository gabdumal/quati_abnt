// # Author-Date Citation Rules. Regras de citação no sistema autor-data.

#import "@preview/quati-abnt:0.3.0" as quati-abnt

#let quati_abnt_bibliography = quati-abnt.bibliography.configure()
#show: quati_abnt_bibliography.apply
#let cite_in_prose = quati_abnt_bibliography.components.cite_in_prose

#set page(paper: "a4", margin: 2cm)
#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")

= Regras de citação no sistema autor-data

Este documento reúne exemplos de aplicação das regras de citação da ABNT NBR
10520:2023, seção 6.1.
Os dados de autoria, data, título e localizador seguem os
exemplos da norma.
Quando a norma não apresenta uma referência completa, os
metadados bibliográficos ausentes foram omitidos intencionalmente no arquivo
BibLaTeX complementar.
Portanto, este documento não constitui, nesta etapa,
um teste de formatação da lista de referências.

== 6.1.1.1 — Pessoa física

Citação entre parênteses: #cite(<authier-revuz:1982:obra_citada>).

Citação em forma narrativa: #cite_in_prose(<authier-revuz:1982:obra_citada>).

Em uma citação direta, o localizador é indicado após o ano: #cite(<derrida:1967:citação_direta>, supplement: [p.
  293]).

== 6.1.1.2 — Pessoa jurídica

Nome completo da instituição: #cite(<organização_mundial_da_saúde:2010:citação_institucional>, supplement: "p. xi").

Sigla da instituição: #cite(<ibge:2011:publicação_institucional>, supplement: "p. 3").

Citação em forma narrativa com indicação da pessoa jurídica: #cite_in_prose(
  <organização_mundial_da_saúde:2010:citação_institucional>,
).

== 6.1.1.3 — Instituição governamental da administração direta

A instituição governamental da administração direta é indicada pelo nome do
órgão superior ou pela jurisdição a que está vinculada.

Citação entre parênteses: #cite(<brasil:1995:plano_diretor_reforma>).

Citação em forma narrativa: #cite_in_prose(<brasil:1995:plano_diretor_reforma>).

== 6.1.1.4 — Fontes sem autoria ou responsabilidade

Título constituído por uma palavra: #cite(<inglês:2012:guia_conversação>, supplement: [p.
  7]).

Na citação em forma narrativa de uma fonte sem autoria, o título é informado
explicitamente porque o Hayagriva 0.10.1 não aplica o elemento de substituição
do CSL nessa forma:
#cite_in_prose(<inglês:2012:guia_conversação>, title_of_authorless_citation: [Inglês], supplement: [p.
  7]).

Título constituído por mais de uma palavra: indica-se a primeira palavra,
seguida de reticências entre colchetes:
#cite(<anteprojeto:1987:lei>, supplement: [p.
  55]).

Título iniciado por artigo: mantém-se o artigo e a palavra seguinte:
#cite(<flor:1995:a_flor_prometida>, supplement: [p.
  4]).

Título iniciado por monossílabo: mantém-se o monossílabo e a palavra seguinte:
#cite(<canaviais:1995:mutilações_lazer_escola>, supplement: [p.
  12]).

== 6.1.2 — Citações com quatro ou mais autores

Este projeto adota, de forma consistente, a forma permitida com o primeiro
autor seguido de *et al.* para obras com quatro ou mais autores, tanto nas
citações entre parênteses quanto nas citações em forma narrativa:
#cite(<maciel:2019:artigo_com_quatro_autores>, supplement: [p.
  163]).
#cite_in_prose(<maciel:2019:artigo_com_quatro_autores>, supplement: [p.
  163]).

== 6.1.3 — Citações entre parênteses

Citação direta com indicação de página: #cite(<clarac:1985:obra_com_bonnin>, supplement: [p.
  72]).

Fonte sem paginação: #cite(<santos:2005:obra_sem_paginação>).

Citação indireta com localizador: #cite(<lopes:2000:citação_indireta>, supplement: [p.
  225]).

Dois autores são separados por ponto e vírgula: #cite(<jossua:1976:obra_com_metz>).

Pessoa jurídica com indicação de página: #cite(<comissão_das_comunidades_europeias:1992:publicação>, supplement: [p.
  34]).

== 6.1.4 — Citações em forma narrativa

Dois autores pessoas físicas são ligados pela conjunção *e*:
#cite_in_prose(<oliveira:1943:obra_com_leonardos>, supplement: [p.
  146]).

Quatro ou mais autores são representados pelo primeiro autor seguido de *et al.*:
#cite_in_prose(<grilli:1991:obra_com_quatro_autores>).

A pessoa jurídica permanece integrada à frase:
#cite_in_prose(<organização_para_cooperação_e_desenvolvimento_econômico:2015:publicação>, supplement: [p.
  18]).

Dois autores são ligados por *e* na citação narrativa:
#cite_in_prose(<merriam:1991:obra_com_caffarella>).

Citação de uma pessoa física com localizador:
#cite_in_prose(<bobbio:1995:obra_com_localizador>, supplement: [p.
  30]).

== 6.1.5 — Autores com o mesmo sobrenome e o mesmo ano de publicação

As iniciais dos prenomes distinguem autores com o mesmo sobrenome e ano:
#cite(<barbosa:1958:inicial_c>) #cite(<barbosa:1958:inicial_o>).

A mesma distinção em citações narrativas:
#cite_in_prose(<barbosa:1958:inicial_c>) e #cite_in_prose(<barbosa:1958:inicial_o>).

Quando as iniciais não forem suficientes para distinguir os autores, indicam-se
os prenomes por extenso:
#cite(<barbosa:1965:cássio>) #cite(<barbosa:1965:celso>).

Citações narrativas para o mesmo caso:
#cite_in_prose(<barbosa:1965:cássio>) e #cite_in_prose(<barbosa:1965:celso>).

== 6.1.6 — Mesmo autor e mesmo ano de publicação

Obras diferentes de um mesmo autor, publicadas no mesmo ano, recebem letras
minúsculas após o ano em ambas as formas de citação.

Citações narrativas: #cite_in_prose(<reeside:1927:primeira_obra>) e #cite_in_prose(<reeside:1927:segunda_obra>).

Citação entre parênteses: #cite(<reeside:1927:primeira_obra>) #cite(<reeside:1927:segunda_obra>).

A mesma regra se aplica às instituições como indicação de responsabilidade:
#cite(<brasil:2005:informação_atenção_básica>) #cite(<brasil:2005:informação_atenção_especializada>).

== 6.1.7 — Mesmo autor e anos diferentes

As datas de obras de um mesmo autor são apresentadas em ordem cronológica:
#cite(<dreyfuss:1989:obra>) #cite(<dreyfuss:1991:obra>) #cite(<dreyfuss:1995:obra>).

O mesmo se aplica a obras dos mesmos três autores publicadas em anos diferentes:
#cite(<cruz:1998:obra_correa_costa>) #cite(<cruz:1999:obra_correa_costa>) #cite(<cruz:2000:obra_correa_costa>).

Citação em forma narrativa:
#cite_in_prose(<cruz:1998:obra_correa_costa>).

== 6.1.8 — Autores diferentes citados em conjunto

As citações de autores diferentes são separadas por ponto e vírgula e ordenadas
alfabeticamente:
#cite(<fonseca:1997:obra>) #cite(<paiva:1997:obra>) #cite(<silva:1997:obra>).

Outro conjunto com anos de publicação diferentes:
#cite(<cross:1984:obra>) #cite(<knox:1986:obra>) #cite(<mezirow:1991:obra>).

#lorem(100)

#bibliography("../../fixtures/bibliography/citation_rules.bib")

#lorem(100)

#lorem(100)

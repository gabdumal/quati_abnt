// # No outlined entries. Sem entradas listáveis.

#import "@preview/quati-abnt:0.3.0" as quati-abnt
#import "../../../template/academic_work/data/data.typ": metadata_of_document

#let academic_work = quati-abnt.academic_work.configure(
  metadata: metadata_of_document,
)
#show: academic_work.apply

#let (include_page_for_list_of_figures, include_page_for_list_of_tables) = academic_work.pages

#include_page_for_list_of_figures()
#include_page_for_list_of_tables()

= Conteúdo

As figuras e tabelas abaixo incrementam seus contadores, mas não devem
aparecer nas listas porque estão explicitamente excluídas dos outlines.

#figure(
  rect(width: 1cm, height: 1cm),
  caption: [Ilustração não listável],
  outlined: false,
)

#figure(
  table(
    columns: 1,
    [Dado],
  ),
  caption: [Tabela não listável],
  outlined: false,
)

#figure(
  rect(width: 1cm, height: 1cm),
  caption: none,
  numbering: none,
)

#figure(
  table(
    columns: 1,
    [Outro dado],
  ),
  caption: none,
  numbering: none,
)

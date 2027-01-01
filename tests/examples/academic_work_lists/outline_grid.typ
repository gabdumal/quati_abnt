// # Outline grid. Grade do sumário.
// NBR 6027:2012 §5.2: all entry titles share the title margin determined by the widest section indicator.

#import "@preview/quati-abnt:0.3.0" as quati-abnt
#import "../../../template/academic_work/data/data.typ": metadata_of_document

#let academic_work = quati-abnt.academic_work.configure(
  metadata: metadata_of_document,
)
#show: academic_work.apply

#let include_page_for_outline = academic_work.pages.include_page_for_outline
#include_page_for_outline()

= Introdução
== Fundamentação teórica
=== Organização dos conceitos
==== Organização interna dos conceitos e das suas relações
===== Um título deliberadamente extenso para demonstrar a quebra de linha e garantir que a continuação permaneça alinhada à primeira letra do título, sem recuar para a coluna dos indicativos

= Resultados
== Discussão

#heading(level: 1, numbering: none)[Referências]

# Project guide

## Purpose and architecture

`quati-abnt` is a Typst package with two document templates and reusable
feature modules.

| Layer | Contents |
| --- | --- |
| Templates | `article` and `academic_work`, each exposed through a public `configure()` function |
| Profile configuration | Profile-specific leading, paragraph spacing, heading emphasis, and pagination options; the common style owns the single default base size and shared relative typography |
| Shared components | Reusable font families, scales, headings, figures, tables, equations, and glossary |
| Reusable modules | Supplementary material, bibliography, footnotes, quotes, links, and editorial notes |

Templates compose the shared components and feature modules. Each profile's
`configure()` receives the complete document metadata once, validates it, and
passes it to the common configuration. The common configuration binds
metadata-aware components and returns the document transformation as `apply`,
so the configured profile exposes one `apply` function and one set of
components without a second metadata argument or profile-specific adapters.
Feature modules can also be used in other Typst documents, but they do not apply
either complete document profile or make the surrounding document
ABNT-compliant.
The bibliography module currently supports author–date citations; numeric
citations and numeric reference ordering are outside the project scope.

## Standards policy

Use requirements in this order:

1. The latest applicable ABNT standard, including its current corrections and errata.
2. The UFJF Centro de Difusão do Conhecimento (CDC) manual only when an ABNT rule is ambiguous; it must not override or add to an explicit ABNT requirement.
3. A documented project convention where ABNT leaves room for a choice.

The CDC manual is a secondary institutional guide, not a substitute for ABNT
standards, and it does not apply wholesale to the `article` template.

## Standards referenced by the project

The editions below identify the standards referenced by the current templates
and design. The repository intentionally does not link to or redistribute
ABNT standards. Reconfirm current editions, corrections, and amendments before
work that depends on a particular clause. In particular, the UFJF manual cites
older editions of some standards.

| Standard | Current edition / status | Project relevance |
| --- | ---: | --- |
| NBR 6022 | 2018 | Scientific-article structure (`article`) and appendix/annex designation in the reusable supplementary-material module. |
| NBR 6023 | 2025 | Reference construction; implementation work remains. |
| NBR 6024 | 2012 | Progressive section numbering and typographic hierarchy. |
| NBR 6027 | 2012 | Table of contents. |
| NBR 6028 | 2021 | Abstracts, reviews, and recensions. |
| NBR 6029 | 2023 | Books and booklets; its single-appendix/annex form is supported by the reusable supplementary-material module. |
| NBR 6034 | 2026 | Index presentation; no dedicated index feature is implemented. |
| NBR 10520 | 2023 | Author–date citation presentation (§6.1), direct-quotation formatting (§7.1), and explanatory notes (§8.2); numeric citations and reference notes are out of scope. |
| NBR 10719 | 2025 | Technical and scientific reports; no report template is implemented. |
| NBR 12225 | 2023 | Spine presentation; no dedicated spine feature is implemented. |
| NBR 14724 | 2024, corrected 2025 | Academic-work presentation (`academic_work`) and appendix/annex semantics in the reusable supplementary-material module. |
| NBR 15287 | 2025 | Research-project presentation; appendix/annex semantics are shared with the reusable supplementary-material module, but no project template is implemented. |
| IBGE, *Normas de apresentação tabular* | 3rd ed., 1993 | Numeric-table presentation, as referenced by NBR 14724. |

The standards list in an example is not a claim that the package implements
every requirement in each listed standard. Support boundaries and known gaps
are described below.

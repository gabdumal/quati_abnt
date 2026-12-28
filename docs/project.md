# Project guide

## Purpose and architecture

`quati-abnt` is a Typst package with two document templates and reusable
feature modules.

| Layer | Contents |
| --- | --- |
| Templates | `article` and `academic_work` |
| Shared components | Typography, headings, figures, tables, equations, glossary, appendices, and annexes |
| Feature modules | Bibliography and citations, footnotes, editorial notes, and links |

Templates compose the shared components and feature modules. Feature modules
can also be used in other Typst documents, but they do not apply either
complete document profile or make the surrounding document ABNT-compliant.
The bibliography module currently supports author–date citations; numeric
citations and numeric reference ordering are outside the project scope.

## Standards policy

Use requirements in this order:

1. The applicable ABNT standard, including its current corrections and errata.
2. The UFJF *Manual de normalização para apresentação de trabalhos acadêmicos*
   (2023), for `academic_work` where it does not conflict with ABNT.
3. A documented project convention where the standards leave room for a choice.

The UFJF manual is an institutional guide, not a substitute for current ABNT
standards, and it does not apply wholesale to the `article` template. Treat
recommendations as advisory unless the project explicitly adopts them as a
convention.

## Standards referenced by the project

The editions below identify the standards referenced by the current templates
and design. They are not a live catalogue of every ABNT revision; check the
[ABNT published-standards catalogue](https://abnt.org.br/normalizacao/normas-publicadas/)
before relying on an edition. In particular, the UFJF manual cites older
editions of NBR 14724 and NBR 6023.

| Standard | Edition referenced | Project relevance |
| --- | ---: | --- |
| NBR 6022 | 2018 | Scientific-article structure (`article`). |
| NBR 6023 | 2025 | Reference construction; implementation work remains. |
| NBR 6024 | 2012 | Progressive section numbering. |
| NBR 6027 | 2012 | Table of contents. |
| NBR 6028 | 2021 | Abstracts, reviews, and recensions. |
| NBR 6029 | 2023 | Books and booklets; referenced by the academic-work example. |
| NBR 6034 | 2026 | Index presentation; no dedicated index feature is implemented. |
| NBR 10520 | 2023 | Citation presentation; current examples focus on §6.1 author–date cases. |
| NBR 10719 | 2025 | Technical and scientific reports; no report template is implemented. |
| NBR 12225 | 2023 | Spine presentation; no dedicated spine feature is implemented. |
| NBR 14724 | 2024, corrected 2025 | Academic-work presentation (`academic_work`). |
| NBR 15287 | 2025 | Research-project presentation; no project template is implemented. |
| IBGE, *Normas de apresentação tabular* | 3rd ed., 1993 | Numeric-table presentation, as referenced by NBR 14724. |

The standards list in an example is not a claim that the package implements
every requirement in each listed standard. Support boundaries and known gaps
are described below.

## Implementation status and known gaps

- Both templates and the shared component library are present.
- `editorial_notes`, `footnotes`, and `links` have documented APIs and
  standalone examples.
- The bibliography module exposes a `configure` entry point and author–date
  citation examples based on NBR 10520:2023 §6.1.
- Reference-list formatting is provisional. Reference types, optional fields,
  punctuation, capitalization, ordering, DOI/URL handling, access dates, and
  rendered layout need systematic verification against NBR 6023:2025.
- Typst 0.15.1 embeds Hayagriva 0.10.1. A known author-disambiguation defect
  can truncate author lists in references when different works share the
  first author's surname and publication year. The bibliography module notes
  document the limitation; affected output must not be treated as compliant.
- The artifact suite checks selected builds, PDF output, and compiler
  diagnostics. It is not a clause-by-clause ABNT certification.

Other open checks include the numeric-table formatter, article submission and
approval dates, typography of captions and links, and pagination across digital
and duplex output. Do not claim complete ABNT conformance for these areas
without checking the relevant standard and rendered output.

## Next bibliography phase

Use NBR 6023:2025 §§7–8 as the basis for the reference-list work: cover every
reference model and normative example, plus the cross-cutting rules for
transcribing elements. For each fixture, record the source metadata, clause or
example and printed page, Hayagriva's parsed representation, the CSL behavior,
and the expected rendered reference. Include permitted missing-field and
combined-field cases. Mark cases unsupported by Hayagriva's data model instead
of silently omitting them.

The [bibliography module notes](modules/bibliography.md) are the detailed
working brief for that phase. They retain the API, processor limitations,
fixture conventions, and implementation questions; this guide keeps only the
project-wide context.

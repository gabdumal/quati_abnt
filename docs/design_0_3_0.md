# quati-abnt 0.3.0 — design decisions and implementation plan

| Property | Value |
|---|---|
| Status | Historical design specification for the 0.3.0 development cycle |
| Package | `@preview/quati-abnt` |
| Target Typst compiler | 0.15.1 |
| Primary document templates | `article` and `academic_work` |
| Normative baseline reviewed | 27 December 2026 |

This document preserves the architectural decisions, standards interpretation, known implementation problems, and milestone plan recorded during the `quati-abnt` 0.3.0 development cycle. It is an archive, not the current implementation specification. Current reusable-module contracts live in `docs/modules/`, local build and artifact-test instructions live in `docs/development.md`, and maintainer conventions live in `docs/AGENTS.md`. The README is the user-facing getting-started guide.

The inspection is source-based. Unless explicitly marked as verified, a behavior described below still requires a Typst compilation and inspection of the resulting PDF. A standards clause being represented in a source comment is not evidence that its output complies.

---

## 1. Decisions for version 0.3.0

The following decisions are settled and constrain the implementation.

| Area | Decision |
|---|---|
| Package distribution | Keep one package, `quati-abnt`, published as one Typst Universe package. Do not split the library or starters into separately published packages. |
| Template choices | Support exactly two document templates for now: `article` and `academic_work`. |
| Reusable features | Keep feature modules independently usable by documents that do not use either document template. Examples include slides, reports, handouts, and custom documents composed by users. This does not add a third document template or promise a complete ABNT profile for those formats. |
| Configuration model | Maintain one coherent ABNT-oriented baseline, with the UFJF manual as a secondary convention source for academic work when compatible. Do not introduce `strict`, `institutional`, and `custom` configuration profiles. |
| Style options | Retain the existing explicit stylistic options and add a new option only when a concrete use case requires it. Do not turn every convention into a user-facing switch. |
| Bibliographic citation system | Support author–date (alphabetical) citations only. Numeric citations and numeric reference ordering are explicitly out of scope. |
| Tables and cuadros | Model `tabelas` and `quadros` as different semantic elements with different formatting and list behavior. |
| Naming | Keep internal file names, exported symbols, variables, functions, and option names in `snake_case`. The public package name and its Typst import alias are `quati-abnt` (kebab-case); this is an intentional exception, not an internal-symbol naming change. See the [Typst identifier syntax](https://typst.app/docs/reference/syntax/#identifiers). Typst permits hyphens in identifiers, so this alias is valid. |
| Examples | Keep populated demonstration content. It is intentional, teaches document composition, and should become an end-to-end integration fixture. |
| Investigation scripts | Keep the Hayagriva/CSL scripts as research tools for now. Redesign them when the bibliography pipeline is actively revised. |
| Development container | Remove the unused `.devcontainer` and Compose setup, along with its dedicated documentation. |
| Title API | Keep one semantic document title in metadata, but render every visible main- and foreign-language title through one `print_title` function that compares the title bundle's language with the document's `main_language`. |

### 1.1 What “reusable feature” means

A feature is reusable when a user can import and apply it in a document that does not call `quati-abnt.article.template` or `quati-abnt.academic_work.template`.

For example, a slide deck should be able to compose the bibliography, citation, link, or editorial-note feature without inheriting A4 page geometry, academic-work margins, section-heading rules, page numbering, or front-matter logic.

A reusable feature:

- has a public export through its module's `lib.typ`;
- does not import either document-template module;
- does not require profile initialization to establish its font, size, or visibility state;
- has documented defaults and accepts explicit options for values that genuinely need customization;
- scopes its show/set rules to the behavior it owns;
- avoids relying on undocumented global state created by `common.template`;
- can be exercised in a small standalone fixture.

The feature may provide ABNT-oriented defaults. Reusability does not mean every feature must be visually neutral; it means its behavior can be selected independently of the two page/document templates.

### 1.2 One package, two starter options

Keep a single package and the current `template/` project structure. The generated project can include both starter directories, with `article/main.typ` as the package's default entry point and `academic_work/main.typ` available as the alternative. The user chooses which starter to develop and may remove the unused directory.

This is not a commitment to publish two packages or two separate Typst Universe entries. The library remains importable from either starter and from unrelated Typst projects.

---

## 2. Architecture and module boundaries

### 2.1 Separate composition from capability

The repository already has useful module boundaries. The goal is not a wholesale directory rewrite. The goal is to make those boundaries real at the API and dependency levels.

There are three conceptual responsibilities:

1. **Shared primitives:** typography, basic layout helpers, semantic components, and common utilities.
2. **Features:** bibliography/citations, footnotes, editorial notes, links, glossary support, figures, tables, equations, appendices, and similar capabilities.
3. **Document templates:** `article` and `academic_work`, which compose the primitives and features into a document structure.

These are architectural layers, not three sets of published packages or three configuration presets. Existing directories and public namespaces can evolve incrementally.

### 2.2 Target dependency direction

The dependency direction should be:

```text
                       user's Typst document
                                |
                +---------------+----------------+
                |                                |
          article template              academic_work template
                |                                |
                +---------------+----------------+
                                |
                shared primitives + feature modules
```

The critical restriction is that feature modules must not depend on `article` or `academic_work`. Templates may compose features; features must not require a template.

The root namespace should continue to expose the modules as a single package, for example:

```typst
#import "@preview/quati-abnt:0.3.0" as quati-abnt

#show: it => quati-abnt.bibliography.template(it)
#show: it => quati-abnt.note.template(it)
```

A user may combine those features with their own page, slide, heading, or layout implementation. Importing a feature must not silently apply the academic-work or article page model.

### 2.3 Current coupling to remove

The following dependencies currently make apparently separate features less reusable than their directory names suggest.

| Current module | Current coupling | Desired boundary |
|---|---|---|
| `footnote` | Imports `common/style.typ` and reads `base_font_size_state` from `common/components/font_family.typ`. | Own its defaults and local options. It may accept explicit font size, font family, separator, and spacing values; it must not need `common.template` to have run. |
| `note` | Imports `common/style.typ`, reads `font_family_for_notes_state` and `should_display_notes_state`, and relies on profile-level typography. | Provide its own default styling and explicit options for typeface, display, colors, borders, and layout. It must work independently, including in slide-like layouts. |
| `bibliography` | Applies ABNT CSL/layout rules globally through a show rule. | Remain an independently usable author–date bibliography feature. Its reference style and presentation options must be explicit and must not depend on page/profile states. |
| `link` | Applies a global color to links, citations, references, and footnote anchors. | Remain usable independently; its default must not introduce colored body text in an ABNT academic-work document. Allow an explicit color override. |
| `common` | Combines style constants, stateful template setup, packages, and many components. | Keep shared primitives available, but avoid making feature modules depend on profile initialization hidden inside `common.template`. |

Do not eliminate Typst `state` categorically. State is appropriate for genuinely sequential or document-wide behavior such as counters and pagination. The problem is using shared state to pass configuration between otherwise independent modules.

### 2.4 Feature API expectations

A feature's public API should be small, explicit, and independent from the caller's page layout. In particular:

- Distinguish a feature's semantic behavior from its visual defaults.
- Prefer named parameters over positional arguments for public formatting options.
- Avoid hidden reads of another module's state.
- Do not assume the body font is a specific family unless the feature's documented default explicitly says so.
- Do not reset global page geometry, margins, or page numbering unless page behavior is the feature's purpose.
- Document whether a function is a show-rule template, a content constructor, or a formatter for a body supplied by the caller.
- Make each feature's exported API consistent with the names re-exported by its `lib.typ`.

The repository should have a small standalone fixture for each feature. At least one composition fixture should import bibliography and editorial notes without importing either document-template namespace.

### 2.5 Bibliography, citations, footnotes, and editorial notes are distinct

Keep the following concepts separate:

- **Bibliography/citations:** academic source citation and reference formatting. For 0.3.0, the supported citation system is author–date only.
  The `cite_prose` helper mirrors Typst's native `cite` calling convention: its first positional `key` must be one Typst label; strings and arrays are rejected. This does not add numeric citation support.
- **Footnotes:** numbered document notes, usually tied to the page and to the relevant ABNT formatting rules.
- **Editorial notes:** author/editor workflow annotations such as TODO, progress, status, or discussion notes. These are not bibliographic citations and are not footnotes.
- **Links and cross-references:** navigation behavior that can be reused by any document.

The current `note` module is an editorial annotation feature. Preserve this distinction in naming and docs; do not describe `note` and `footnote` as interchangeable.

---

## 3. ABNT and UFJF convention policy

### 3.1 Authority order

Use this order when a formatting decision is made:

1. Applicable current ABNT standard and its corrigenda/errata.
2. UFJF's *Manual de normalização para apresentação de trabalhos acadêmicos* (2023), as an institutional convention layer for `academic_work`, where it is compatible with the current ABNT standard.
3. A documented project convention where the standard and manual leave room for a decision, or where a universally available implementation choice is needed.

A local convention may be more specific than the standard. It must not contradict a mandatory ABNT requirement. When a manual recommendation differs from an ABNT recommendation, record the chosen convention and explain the trade-off. Where a current standard supersedes an older standard cited by the manual, use the current standard.

The UFJF manual is specifically for academic works. It should not be applied wholesale to the `article` template. The article template follows NBR 6022 and its referenced standards; the UFJF manual may inform shared visual choices only where that is intentional and compatible.

### 3.2 Do not create three broad configuration profiles

The package will have one ABNT-oriented baseline, plus the specific options already exposed for typography and presentation. It will not add generic `strict`, `institutional`, and `custom` modes.

Examples of legitimate explicit options include:

- font family for body, highlighted text, mathematics, and monospaced text;
- use of uppercase versus a larger typographic highlight for heading hierarchy;
- digital versus print-oriented academic-work output (all-anverso pages versus physical anverso/verso pages);
- whether page numbers are printed;
- link/cross-reference color where the document context permits it;
- feature-specific options needed to reuse a module in another kind of document.

A new option should be added only when there is a real, supportable variation. A convention that is selected once for the package should simply be implemented as the package default, not exposed as a configuration matrix. The academic-work choice between a digital, single-sided PDF and a print-oriented, duplex PDF is a supported output option, not a broad configuration profile; it must be preserved through the pagination redesign.

### 3.3 Font availability

NBR 14724:2024 recommends 12 pt for ordinary text and smaller, uniform type for specified exceptions. It does not prescribe Times New Roman or Arial as font families.

The UFJF manual (2023, p. 7) names Times New Roman and Arial. The package uses open fonts by default:

- `Liberation Serif`;
- `Liberation Sans`;
- `Liberation Mono`;
- `New Computer Modern` / `New Computer Modern Math`.

This is a deliberate project-level departure from the manual's literal font list, motivated by availability across operating systems and reproducible builds. It is not a conflict with the font-family requirements of NBR 14724:2024, because that standard does not name a required typeface. The package must not claim that Liberation fonts are metrically identical to Microsoft fonts. Existing font-family options remain the supported way to select a locally available typeface.

For a document where UFJF explicitly requires the named fonts, the user/institution may supply them and choose them through those options. The project should not distribute proprietary Microsoft fonts or make them a dependency.

### 3.4 Color

NBR 14724:2024, 5.1 requires text to be black; other colors may be used only in illustrations. The UFJF manual (2023, p. 7) states the same rule.

The current starter explicitly passes the `color_of_links` constant, which is a dark blue, so its rendered links/citations can differ from the required black text. The default for links, citations, references, and footnote anchors in the two document templates should be black/inherited text color. Keep a color option for documents where the user deliberately wants colored links, including non-ABNT compositions such as slides.

### 3.5 Optional recommendations are not hard validation failures

Where a standard says “recomenda-se” or “convém”, the implementation should not silently convert the recommendation into a mandatory requirement. It may choose a default convention, and it may warn when a document differs, but it should not falsely report an automatic validation failure.

For example, NBR 6028:2021 4.1.8 says it is advisable for abstracts to have 150–500 words in academic works and 100–250 words in journal articles. These are recommended lengths, not unconditional compile-time limits.

---

## 4. UFJF manual (2023) cross-check against current ABNT

The uploaded source is *Manual de normalização para apresentação de trabalhos acadêmicos*, Centro de Difusão do Conhecimento, Universidade Federal de Juiz de Fora, 2023. The analysis below refers to the **printed page numbers inside the manual**, not the PDF viewer page count.

The manual cites some older standards in its bibliography (notably NBR 14724:2011 and NBR 6023:2018). Its instructions therefore need to be checked against later editions. The manual remains a useful UFJF convention source, but it is not a substitute for the current standards.

| Topic | UFJF manual (2023) | Current rule / assessment | 0.3.0 decision |
|---|---|---|---|
| Paper and margins | p. 7–8: A4; for the electronic-file workflow, information on the front only; 3 cm top/left and 2 cm bottom/right. | NBR 14724:2024, 5.1 uses A4 when printed and defines 3/2 cm margins for the front; mirrored 3/2 cm margins for the back. It recommends using front and back for textual and post-textual matter. | Keep the UFJF front-only arrangement as the default for `academic_work`. Preserve the existing duplex option; when enabled, mirror margins and use recto/verso page-number placement. The manual's single-sided digital workflow is a local choice, not a contradiction. |
| Body typeface | p. 7: Times New Roman or Arial, size 12. | NBR 14724:2024, 5.1 recommends size 12 but does not prescribe those families. | Keep open-source defaults. Document the deviation from the manual's literal family list; do not package proprietary fonts. |
| Text color | p. 7: black, with other colors only for illustrations. | NBR 14724:2024, 5.1: text black; other colors only for illustrations. | Make black/inherited text color the ABNT template default, including links and citations. |
| Smaller text | p. 7: one point smaller for long quotations, footnotes, page numbers, and illustration/table sources and legends. The examples on pp. 30–32 show the designator/title at ordinary body size and the source smaller. | NBR 14724:2024, 5.1 recommends smaller uniform text for long quotations, footnotes, pagination, cataloging data, and sources/legends of illustrations and tables. It does not list illustration/table titles as a smaller-font exception. | Keep smaller text for the listed exceptions. Keep illustration/table titles at the ordinary text size. Interpret the manual's word “legenda” as source/legend material, not as a reason to shrink the title. |
| Line spacing | p. 7: generally 1.5; single for long quotations, footnotes, nature text, references, and illustration/table legends. However, pp. 30–32 also describe or demonstrate illustration/table titles at 1.5 spacing, so the manual is internally ambiguous on captions. | NBR 14724:2024, 5.2: 1.5 generally; single for long quotations, footnotes, references, illustration/table titles, sources and legends, and nature text. | Follow the newer NBR. The title must be single-spaced but remains ordinary body size; source/legend text is smaller and single-spaced. |
| Paragraph/heading spacing | p. 7–9: 1.5 spacing before/after headings; primary sections begin on a new page; headings align with the numbering hierarchy. | NBR 14724:2024, 5.2.2 requires 1.5-line spacing around headings; primary sections start on a new page in single-sided work and on an odd page in duplex work. | Keep this convention. Implement heading spacing separately from paragraph line leading and paragraph-to-paragraph spacing. |
| Section terminology | p. 9–10 consistently describes sections and subsections. | NBR 14724:2024, 4.2.2 explicitly says academic work must not be divided into chapters; it must be organized into sections. | Replace the current `Capítulo` supplement in `academic_work` with section terminology. Update labels and example prose that call the sections chapters. |
| Page counting | p. 8: count from the title page; show page number from the introduction; cataloging page is not counted/numbered. | NBR 14724:2024, 5.3: pre-textual pages are counted but not numbered; the cataloging-data page on the verso is neither counted nor numbered. For electronic files, cataloging data appears immediately after the title page (4.2.1.1.2), occupying the equivalent front-matter position. | Retain the UFJF convention that the cataloging-data page does not advance the logical page sequence. Model physical pages separately from counted/displayed pages, and verify the electronic PDF sequence and duplex sheet mapping. |
| Cover/title page data | p. 11–14: institution, faculty/course, author, title, place/year; volume data is not emphasized in the example. | NBR 14724:2024, 4.1.1 and 4.2.1.1.1 specify volume identification when there is more than one volume. | Keep UFJF-specific institutional lines. Ensure volume identification is available on both cover and title page when applicable. |
| Dedication/epigraph placement | p. 19 and p. 23: dedication/epigraph placement suggestions allow flexibility; no heading on dedication or epigraph pages. | NBR 14724:2024, 5.2.4 recommends positioning from the middle of the text area toward the right margin, at the bottom of the page. This is a recommendation, not a mandatory placement rule. | Keep one documented project placement consistent with the UFJF manual/current starter. Do not claim the manual's alternate placement is a mandatory ABNT position. The no-title/no-number treatment remains. |
| Pre-textual epigraph citations | p. 23: treats the epigraph as a citation and says the source must appear in references. | NBR 14724:2024, 4.2.1.6 says a pre-textual epigraph does not need to follow NBR 10520; epigraphs on opening pages of primary sections do follow 5.5. | Retain the UFJF rule as a stricter local convention if desired: list the source in references. Document that this is the UFJF convention, not an ABNT requirement for the pre-textual epigraph. |
| Abstract length | p. 25–27: 150–500 words. | NBR 6028:2021, 4.1.8 says 150–500 words for academic works and technical/scientific reports, and 100–250 for journal articles; it uses “convém”. | Apply the 150–500 recommendation to `academic_work` and 100–250 to `article`. Treat these as advisory validation warnings, not hard compilation errors. |
| Abstract construction | p. 25–27: one paragraph; objective, method, conclusion; third person; keywords beneath. | NBR 6028:2021 requires a concise paragraph with no topic enumeration; third person is recommended. | Keep one-paragraph construction. Preserve third-person writing as a UFJF/project convention, not as a mandatory ABNT rule. |
| Keywords | p. 25–28: label, lowercase words, semicolon-separated, final period. | NBR 6028:2021, 4.1.7: separated by semicolon, end with period, lower-case initials except proper nouns and scientific names. | The manual is aligned; preserve capitalization exceptions and do not automatically lowercase proper nouns/scientific names. |
| Illustrations and `quadros` | p. 29–30: `quadros` are illustrations; caption above; source below; list of illustrations. | NBR 14724:2024, 4.2.1.9 and 5.8 lists `quadros` among illustrations. | Keep `quadros` in the illustration family and list of illustrations. Give them their own semantic formatter/presentation style. |
| Tables | p. 31–33: separate list of tables; tables contain numeric data; title centered; source aligned left; no lateral borders. | NBR 14724:2024, 4.2.1.10 and 5.9 treats tables separately and refers to IBGE's *Normas de apresentação tabular*. | Preserve a separate table family and list. Apply IBGE table conventions to numeric tables; do not apply this styling to `quadros`. |
| Long quotations | p. 43–44: more than three lines, 4 cm left offset recommended, one point smaller, single-spaced, no quotation marks. | NBR 14724:2024, 5.1–5.2 requires smaller uniform text and single spacing for direct quotations over three lines. | Retain the UFJF 4 cm convention and make sure inherited paragraph indentation is reset. |
| Footnotes | p. 45: inside margins, single spacing, 5 cm rule, smaller font; continuation lines align under note text. | NBR 14724:2024, 5.2.1 also explicitly requires no spacing between notes. | Retain 5 cm rule and smaller single-spaced text; set inter-note gap to zero and verify continuation-line alignment. |
| References | p. 46–48: left aligned, single spacing, one simple line between entries; cites NBR 6023:2018. | NBR 6023:2025, 6.3: single-spaced, left aligned, separated by one blank line of single spacing. | Layout convention remains aligned. Update CSL content to 6023:2025 and reset inherited justification/first-line indent. |
| Appendices and annexes | p. 47: uppercase type word, letter, dash, title; centered and same highlight as primary sections. | NBR 14724:2024, 4.2.3.3–4: uppercase label, consecutive capital letters, dash, title, same typographic highlight as primary sections. | The manual is aligned. Ensure these titles are centered, including when their headings carry alphabetic labels. |
| Numeric citations | p. 44–45 shows numeric examples as an available citation option. | NBR 10520:2023 permits author–date or numeric calling systems. | Numeric system is deliberately out of scope. Support author–date only; do not claim the package supports every citation option allowed by ABNT. |

### 4.1 Standards edition inventory

The current standards relevant to the two supported templates are:

| Standard | Edition to use in this design | Role |
|---|---|---|
| NBR 14724 | 2024, corrected version 01.04.2025 | Academic-work presentation |
| NBR 6023 | 2025 | Reference-list construction |
| NBR 10520 | 2023 | Author–date citation presentation |
| NBR 6028 | 2021 | Abstracts, keywords, review and recension rules |
| NBR 6024 | 2012 | Progressive section numbering |
| NBR 6027 | 2012 | Table of contents |
| NBR 6022 | 2018 | Scientific articles |
| NBR 12225 | 2023 | Spine, only if this output is implemented |
| NBR 6034 | 2026 | Index, if index output is implemented |
| IBGE, *Normas de apresentação tabular* | 3rd edition, 1993 | Presentation of statistical/numeric tables, referenced by NBR 14724:2024 |

The UFJF manual's references to NBR 14724:2011 and NBR 6023:2018 are outdated. NBR 14724:2024 explicitly cancels and replaces the 2011 edition; its corrected version incorporates Errata 1 of 01.04.2025. NBR 6023:2025 replaces the 2018 edition. The manual also lists NBR 12225:2004; use the 2023 edition if spine support is introduced. NBR 14724:2024 references NBR 6034 for optional indexes, and a new NBR 6034:2026 edition was published on 08.09.2026. The current repository does not expose a dedicated index feature, so do not claim index conformance until that feature is implemented and checked against the 2026 edition.

NBR 15287 (research projects) and NBR 10719 (technical reports) are not supported document templates in 0.3.0. Their presence in an example's standards list must not be interpreted as a commitment to support research-project or technical-report profiles.

---

## 5. Required semantic distinction: `tabela` versus `quadro`

ABNT does not treat a `tabela` and a `quadro` as interchangeable visual forms.

- A **tabela** is a tabular presentation in which numeric data is central. NBR 14724:2024, 5.9 directs table presentation to IBGE's tabular-presentation rules. The table feature therefore needs a dedicated numeric-data layout: no vertical boundary rules, horizontal rules limited to the appropriate header and table boundaries, explicit source/notes, and alignment suitable for the data.
- A **quadro** is an illustration type. NBR 14724:2024, 4.2.1.9 includes `quadros` in the list of illustrations; the list of tables is separately defined in 4.2.1.10. UFJF's 2023 manual illustrates a boxed/grid `Quadro` in its illustration examples (printed p. 55). A quadro can therefore use a closed border/grid and belongs with illustrations, not with statistical-table styling.

The repository already demonstrates part of this distinction: the academic-work example uses a `figure` with `kind: "board"` and `supplement: "Quadro"`, while numeric content uses Typst tables through `format_table`. Keep that semantic distinction and make it explicit in the public component API.

Required behavior:

1. `tabela` has its own counter/list behavior and uses the IBGE-oriented formatter.
2. `quadro` is an illustration (or a dedicated semantic wrapper around an illustration) and appears in the list of illustrations, optionally in a dedicated list if the user chooses that specific list convention.
3. The formatting of a `quadro` must not be changed by `format_table`.
4. A layout that resembles a grid does not by itself make an item a `tabela`; classification is based on the kind of information represented, especially whether numeric data is central.
5. A `quadro` and a `tabela` both require a title and source/notes where applicable, but their border, alignment, numbering, and listing behavior differ.

Current defect: `format_table` applies a bottom stroke to every row (`bottom: 1pt`), despite its comment describing a rule only at the bottom of the table. It also hard-codes first-column-left/rest-right alignment and reduces the font size of the entire table. The IBGE formatter needs a correction and a more explicit API, while quadro styling remains separate.

---

## 6. Problems found in the current source

This register is based on inspection of the current source tree. Priority indicates order of work, not a claim that every issue blocks compilation.

### P0 — resolve before treating 0.3.0 as ready

| Problem | Current location | Required work |
|---|---|---|
| Article starter/API divergence | `template/article/content/pre_textual.typ`, `src/article/components/opening.typ`, `src/common/components/lib.typ` | The starter calls `include_opening` with old arguments (`subtitle`, `title_in_foreign_language`, `title`), while the implementation expects `title_in_main_language` and `titles_in_foreign_languages`. The starter also imports `print_title` from the common public component index although it is not exported there. Align the starter and exported API. |
| Unified title rendering | `src/article/components/opening.typ`, `src/common/components/title.typ`, academic-work title-page components | Resolved through one `print_title` function for visible titles in either language. It receives the title's language bundle and the document's `main_language` bundle, compares canonical tags, and applies `foreign_text` only for a language mismatch. Semantic document-title metadata remains registered once from `main_language`. |
| Academic work says “Capítulo” | `src/academic_work/template.typ`; example labels and prose under `template/academic_work/content/` | NBR 14724:2024, 4.2.2 states that academic work must not be divided into chapters; it must be organized into sections. Use `Seção` / `Subseção` terminology in heading supplements, cross-reference text, labels, and demonstration prose. |
| Cataloging page counting | `src/academic_work/pages/pre_textual/cataloging_in_publication.typ`, `src/academic_work/components/page.typ` | Cataloging data must not advance the logical page sequence under the UFJF convention, and must not display a page number. For electronic output, place the data immediately after the title page. Verify how that page maps to the verso/front-matter sequence in the PDF and in duplex output; do not decrement Typst's physical page counter to fake a logical count. |
| Physical and logical page state are conflated | `src/academic_work/components/page.typ` | The code decrements `counter(page)` for excluded pages. Keep the physical page counter intact for physical page/parity decisions; maintain a separate logical page count for the displayed academic-work sequence. Test front matter, blank pages, cataloging data, duplex output, appendices, and annexes. |
| Bibliography inherits common paragraph rules | `src/bibliography/main.typ`, `src/common/template.typ` | The bibliography sets leading/spacing but does not explicitly reset paragraph justification and first-line indent. NBR 6023:2025, 6.3 requires left alignment, single spacing, and one blank single-spaced line between entries. Set these rules explicitly. |
| CSL must be audited for NBR 6023:2025 | `src/bibliography/bibliography_style.csl`, `bibliography_style_prose.csl` | Review every reference-type branch, punctuation, missing data, DOI/URL selection, access dates, and the current abbreviation/placeholders against 6023:2025. The current access macro can suppress a URL when a DOI exists even where the branch does not emit the DOI. Do not patch this with blind string replacements. |

### P1 — formatting and modularity corrections

| Problem | Current location | Required work |
|---|---|---|
| Section and subsection supplements are duplicated in profiles | `src/article/template.typ`, `src/academic_work/template.typ`, `src/common/template.typ` | Define the shared `Seção` / `Subseção` heading supplements once in the core/common heading layer. Remove the duplicate declarations from both profile templates. Keep academic-work-only page-start behavior in that profile; it is not part of the shared heading-name semantics. |
| Feature modules require profile state | `src/footnote/main.typ`, `src/note/main.typ`, `src/common/components/font_family.typ`, `src/common/template.typ` | Remove implicit dependencies on `common.template` and shared font states from reusable features. Provide feature-local defaults and explicit options. |
| Footnotes have a gap between entries | `src/footnote/main.typ` | NBR 14724:2024, 5.2.1 requires no space between footnotes. Change the inter-note gap to zero and verify the continuation line begins below the first letter of the note text, not below the superscript marker. |
| Footnote body may inherit paragraph indentation | `src/footnote/main.typ` | Explicitly reset first-line indentation for note text. Keep the marker in its own layout column and align continuation lines under the first letter of the note body. |
| Long-quotation paragraph indentation | Common quotation/paragraph formatting | Reset first-line indentation for block quotations while retaining the UFJF 4 cm left-offset convention, smaller font, and single line spacing. |
| Figure/table caption line spacing | `src/common/components/figure.typ`, table title formatter | NBR 14724:2024, 5.2 requires single spacing for illustration/table titles. The title is not, by itself, a smaller-font exception; sources and legends are smaller and single-spaced. The current figure title uses common 1.5 spacing. |
| Table borders and alignment | `src/common/components/table.typ` | Fix the bottom stroke applied to every row. Make numeric/data alignment intentional rather than assuming all columns after the first are numeric. Do not shrink all table content automatically without a specific requirement. |
| Appendix/annex heading alignment | `src/common/components/heading.typ` | The current centering branch checks `numbering == none`, but appendix/annex headings carry alphabetic numbering. Treat appendix and annex titles as unnumbered section titles for centering while preserving their letter and label prefix. |
| Heading number/title gap | `src/common/components/heading.typ` | Use one ordinary inter-word space between the section indicator and title, not the measured width of a dash. Review vertical spacing for accidental double application. |
| Text spacing abstractions are conflated | `src/common/style.typ` | Separate line leading, paragraph-to-paragraph spacing, heading spacing, and block spacing. Typst's `par.leading` is not interchangeable with `par.spacing`; verify by rendered output rather than assuming a simple multiplier reproduces Word's 1.5 line-spacing value. |
| Link color conflicts with black text | `src/link/main.typ`, article and academic-work starter main files | Default to black/inherited text color for the two ABNT templates. Preserve the explicit color option for users who intentionally want another color. |
| Article dates are missing from metadata/API | `src/article/components/opening.typ`, `template/article/data/data.typ` | NBR 6022:2018, 5.1.4 requires submission and approval dates (day, month, year). Add structured metadata and a corresponding rendering location. |
| Quadro/table API is not explicit enough | `src/common/components/figure.typ`, `src/common/components/table.typ`, common component exports | Make the `quadro` versus `tabela` distinction explicit in semantic helpers, list behavior, numbering, and styles. Preserve the current demonstration of `kind: "board"`. |
| Editorial note state and clipping | `src/note/main.typ` | Keep editor note types/statuses, but make visibility and typeface local configuration. Review `breakable: false` and `clip: true` so long notes do not disappear or overflow in slide and document layouts. |

### P2 — platform maintenance and regression control

| Problem | Current location | Required work |
|---|---|---|
| Typst baseline | Project package/development workflow | Validate against Typst 0.15.1. Pin the compiler version used in CI/release verification rather than relying on an implicit local version. |
| Dependency version drift | package imports / package lock | Verify `glossarium`, `subpar`, and `equate` against Typst 0.15.1. Check the current `equate` release and its minimum Typst requirement; update only after compilation and output tests. |
| No repeatable PDF regression suite | examples/templates | Turn populated `article` and `academic_work` examples into integration fixtures. Add small isolated component fixtures and compare PDF output. |
| Page geometry is not tested | `academic_work/components/page.typ` | Verify page numbers are placed 2 cm from the top edge, with the last digit 2 cm from the right edge on anverso and the left edge on verso. Verify all page margins and physical page parity from the PDF. |
| Article/academic starter imports can drift | `template/*/packages.typ`, public `lib.typ` files | Add compile tests for the two starter projects and for public module imports. |


### 6.1 Phase 0 implementation record

Phase 0 applies the P0 corrections identified in the initial repository audit.
The following changes are implemented in the source tree; they do not imply that
the package has completed PDF-level or full ABNT certification.

| Area | Phase 0 result | Notes / remaining validation |
|---|---|---|
| Article starter API | Updated `include_opening` calls to `title_in_main_language` and `titles_in_foreign_languages`; the foreign-language title is passed as the expected structured value. | The starter no longer imports an unused `print_title` symbol. |
| Public title helper | Exported one language-aware `print_title` from `common.components.lib`. | It accepts `title_language_metadata` and `main_language` bundles and shares title/subtitle layout across both language paths. |
| Academic-work title | The title page registers the canonical document title through shared metadata and renders the main and translated titles through `print_title`. | Cover, approval page, and cataloging data use the same helper for their main-language title copies. |
| Academic-work structure | Heading supplements use `Seção` and `Subseção`. Example labels and cross-reference prose use section terminology; README guidance no longer calls the main divisions chapters. | The terminology is corrected, but the supplement declarations remain duplicated across the two profile templates for now. Move them into core as specified in section 7.3. |
| Cataloging page | Built-in and custom cataloging pages are both excluded from the logical page sequence and remain unnumbered. | The implementation no longer decrements Typst's physical page counter. Physical page parity is retained for duplex placement. PDF sequence and recto/verso behavior still require visual verification. |
| Bibliography paragraph | Explicitly disables justification and first-line indentation while retaining single line spacing and one blank single-spaced line between entries. | Requires PDF output review for actual font metrics and inter-entry spacing. |
| CSL publisher data | Both CSL styles use `[S. l.]`, `[s. n.]`, and `[S. l.: s. n.]` according to which publication fields are missing. | The old `[S.l.]` / `[S.n.]` spellings were removed. |
| CSL publication date | The reference-list macro no longer invents a generic `[S.d.]` marker. It renders supplied `issued` dates; missing dates must be supplied as an estimated/uncertain date in the reference data as required by NBR 6023:2025 8.6.1.3. | The separate `date-year` macro remains for author–date citation rendering; it is not the reference-list date formatter. |
| CSL digital identifiers | The shared access macro emits a DOI and URL when both are present; access date is printed with a URL. Branch-level DOI calls were removed to avoid duplicate DOI output. | Every reference type still needs fixture-based output verification; this corrects the cross-branch suppression/omission defect but is not a full CSL certification. |
| Article appendix label | The article example now uses a distinct appendix label rather than reusing its annex label. | Cross-reference behavior should be verified by compiling the starter. |
| Documentation and naming | Replaced the stale `TODO.md` roadmap with a pointer to this design register; updated README guidance for standalone features and section terminology; restored the public template import alias to the required `quati-abnt` kebab-case spelling. | Internal file names, exported feature names, functions, variables, and options remain `snake_case`; the package name and its root import alias remain `quati-abnt`. |

The CSL changes reflect NBR 6023:2025's publication-place/publisher missing-data forms,
its guidance to use an estimated date when the year cannot be identified, and
examples where DOI and URL are both present. The standard does not authorize
software to infer a publication date; the reference author must supply the
appropriate bracketed date.

#### Phase 0 verification

- CSL XML well-formedness is checked for both regular and prose styles.
- Static source checks cover updated API names, distinct appendix/annex labels,
  removal of physical page-counter mutation, and absence of chapter terminology
  in the academic-work profile and its starter content.
- `git diff --check` is used to catch whitespace errors.
- Typst compilation and PDF visual checks remain outstanding when the Typst CLI
  is unavailable; no render-level correctness is claimed by this source-only phase.

---

## 7. Planned cross-cutting redesign

The changes in this section are **planned work**, not claims about the current implementation. Phase 0 corrected immediate source defects. The next redesign must establish shared semantics before attempting a broader refactor of layout and state.

### 7.1 Preserve and clarify digital versus print output

The academic-work template already exposes `should_consider_only_odd_pages`. Its current meaning is:

- `true`: a digital/single-sided document; every PDF page is treated as an **anverso**;
- `false`: a print-oriented/duplex document; PDF pages alternate between **anverso** and **verso**.

This is a supported and intentional user-facing option. It must not disappear during the redesign. The boolean name is indirect, so the target API should express the choice directly:

```typst
#show: it => quati-abnt.academic_work.template(
  it,
  output_mode: "digital", // or "print"
)
```

The target behavior is:

| Concern | `digital` | `print` |
|---|---|---|
| Physical page side | Every page is anverso. | Physical pages alternate between anverso and verso. |
| Horizontal margins | Fixed left/right margins: 3 cm left and 2 cm right, following the UFJF electronic-file convention. | Mirrored inner/outer margins: 3 cm inner and 2 cm outer. |
| Page-number position | Upper-right position on pages whose number is displayed. | Upper-right on anverso and upper-left on verso, using the physical side. |
| Primary academic-work sections | Start on a new page. | Start on an anverso page; insert a parity page only when needed. |
| Verso-specific content | There is no verso side in the PDF's page model. The cataloging-data page is emitted as its own digital PDF page in the required position, while its counting treatment remains explicit. | Cataloging data occupies the verso of the title-page sheet, in accordance with the applicable standard and the verified UFJF convention. |

`digital` should remain the default because that preserves the current default behavior and the UFJF manual's electronic-file workflow. `print` is an explicit output mode, not a third document profile and not a generic configuration preset. The choice initially belongs to `academic_work`; do not impose duplex behavior on `article` without a separate standards or publication requirement.

Migration rule: keep `should_consider_only_odd_pages` working until `output_mode` is implemented and tested. During the transition, map `true` to `"digital"` and `false` to `"print"`. If both arguments are supplied, reject the ambiguous combination or define and document an explicit precedence; do not silently choose one. Once starter examples and documentation use `output_mode`, retire the boolean only in a deliberate compatibility change.

### 7.2 Define physical pages, logical pagination, and visible numbering separately

The current implementation has begun separating the native Typst page counter from a custom count, but the model and page-role policy need to be formalized before more changes are made. Three concepts must remain independent:

1. **Physical page index** — the position of an emitted page in the PDF. It advances for every actual PDF page, including covers, cataloging pages, intentionally blank parity pages, and pages that are not part of the logical pagination sequence. It is supplied by Typst's physical page position (for example, `here().page()`) and must never be decremented or reset to fake a logical count.
2. **Logical page number** — the sequential number assigned to a page when the applicable ABNT/UFJF pagination rules say that page participates in the document count. It is independent of physical parity and of whether the number is printed.
3. **Visible page number** — whether the logical number is displayed on a particular page. Pre-textual pages can contribute to the logical sequence while hiding the number; the first textual page displays the logical number reached after the front matter.

The implementation should attach an explicit page role or page policy to structural pages, rather than infer all behavior from the physical page index. The initial policy matrix is:

| Page role | Physical page exists? | Advances logical count? | Displays number? |
|---|---:|---:|---:|
| Cover | Yes | No | No |
| Title page | Yes | Yes | No |
| Cataloging data | Yes | No, following the UFJF convention and the NBR exception for cataloging data on the title-page verso | No |
| Other pre-textual pages | Yes | Yes | No |
| Textual pages | Yes | Yes | Yes |
| Post-textual pages (references, appendices, annexes, etc.) | Yes | Yes | Yes |
| Deliberately inserted blank parity page in print output | Yes | No if it is before the title page; yes if it is after the title page and within the counted sequence | No |

The cataloging-data placement differs by output mode: it is the title-page verso in `print`, while the digital PDF must represent it as a separate anverso page in the required location. In both modes, its exclusion from the logical sequence is a deliberate page-role rule; it is not achieved by altering Typst's physical page counter. The cover and any blank parity page inserted before the title page are also physically present but precede the start of logical pagination.

Implementation requirements:

- Keep Typst's physical page counter native and monotonic. Physical parity, margin mirroring, blank-page insertion, and recto/verso number placement must use that physical index.
- Introduce a dedicated logical pagination counter or equivalent deterministic mapping. Advance it only for page roles marked as counted.
- Keep `count_this_page` and `display_this_page_number` as separate decisions. Hiding a number must not stop the logical count; excluding a page from the count must not alter physical parity.
- Apply logical-page increments at deterministic page-start positions in document flow, not by mutating state from a header that may be reevaluated during layout. Prototype and test the exact Typst mechanism before choosing the final implementation.
- Ensure the first textual page displays the correct logical number after all pre-textual pages, while the cover and cataloging data remain excluded as defined above.
- Treat automatically inserted blank pages as real physical pages. Their logical-count treatment must be explicit, tested, and consistent in the page-role policy; do not let them silently shift only the physical parity while leaving the logical sequence undefined.
- Do not decide anverso/verso from the logical page number. An excluded cataloging page and an inserted blank page still occupy physical positions and therefore affect physical parity in print mode. The cover is a physical page in the generated starter PDF but does not begin logical pagination; the title page begins logical page 1. A blank parity page before the title page remains outside the logical sequence, while a blank page inserted later is counted once unless a specific standards-based exception is recorded.

Required test sequence for both output modes: cover; title page; cataloging data; approval page; optional dedication/acknowledgments/epigraph; lists and contents; first textual page; a primary section that needs an inserted parity page in print mode; references; appendix; annex. Tests must assert physical page index, physical side, logical number, and visibility separately for every page role.

### 7.3 Centralize shared section and subsection semantics in core

Both supported profiles use the same heading terminology: **Seção** for level 1 and **Subseção** for level 2 and deeper levels. This is shared document semantics, not an academic-work-only or article-only styling decision.

Move the `heading.supplement` declarations into the common/core heading layer (the shared template or shared heading component). Remove the duplicate declarations from `src/article/template.typ` and `src/academic_work/template.typ`. The common layer owns:

- the shared `Seção` / `Subseção` labels;
- the default progressive-numbering semantics and common heading formatting;
- consistent labels in document headings, references, and generated outlines.

Profiles may still configure presentation where the requirements genuinely differ. In particular, `academic_work` retains its rule that primary sections start on a new page and, in print mode, on an anverso page. That page-flow policy belongs to the academic-work profile and must not be moved into the shared heading-name definition. The article profile must not inherit academic-work page breaks merely because it shares heading terminology.

Acceptance checks: compile both starters and verify the same level-1/level-2 supplements in visible headings and outlines; verify that academic-work page-start behavior varies with `output_mode` while article pagination is unchanged.

### 7.4 Shared document metadata for multilingual titles and abstracts

The article and academic-work profiles consume one `document_metadata`
dictionary organized by language. The main language and each foreign language
bundle its document title with the abstract written in that same language:

```typst
#let document_metadata = (
  main_language: (
    language: "pt-BR",
    document_title: (
      text: [Título principal],
      subtitle: none,
    ),
    abstract: (
      element_title: [RESUMO],
      body: [Texto do resumo em português.],
      keywords_title: [Palavras-chave],
      keywords: ("primeira palavra-chave", "segunda palavra-chave"),
    ),
  ),
  foreign_languages: (
    (
      language: "en-US",
      document_title: (
        text: [Main title in English],
        subtitle: [Optional subtitle],
      ),
      abstract: (
        element_title: [ABSTRACT],
        body: [Abstract text in English.],
        keywords_title: [Keywords],
        keywords: ("first keyword", "second keyword"),
      ),
    ),
  ),
)
```

The contract and rendering rules are:

- `document_metadata` has exactly two top-level fields: `main_language` and `foreign_languages`.
- `main_language` is one language bundle. `foreign_languages` is an ordered array of zero or more bundles with the same shape.
- Each bundle has `language`, `document_title`, and `abstract`. `document_title` has `text` and optional `subtitle`; `abstract` has `element_title`, `body`, `keywords_title`, and a non-empty `keywords` array.
- The language tag applies to both the title and abstract in its bundle. A translated title cannot exist without its corresponding abstract, and an abstract cannot be listed under a different language from its title.
- The `article` profile requires its main-language bundle; foreign-language bundles are optional. The `academic_work` profile additionally requires at least one foreign-language bundle.
- Language tags use the deliberately supported subset `language[-Script][-REGION]`: a two- or three-letter language subtag, optionally followed by a four-letter script and a two-letter ISO 3166-1 region code. Examples: `pt-BR`, `en`, `zh-Hant-TW`. Matching is case-insensitive. This deliberately excludes numeric region subtags, BCP 47 extensions, variants, and private-use subtags because Typst 0.15.1 text metadata exposes only two-letter region codes.
- The semantic Typst document title and base document language come from `main_language`. Every visible title copy uses the same `print_title` function, which compares the title bundle's canonical language tag with `main_language` and applies foreign-language treatment only when they differ.
- Article openings and academic-work title pages display foreign-language titles in `foreign_languages` order. Abstract pages follow that same order: main-language abstract first, then each foreign-language abstract.
- Validation rejects missing bundle fields, empty title/abstract content, malformed language tags, duplicate language tags, empty labels/keywords, and missing profile-required foreign-language bundles. It does not impose abstract word-count limits; recommendations are guidance rather than hard compilation errors.

This structure is the public contract for both profiles. It keeps each
language's title and abstract together while leaving each profile responsible
for its own page placement and presentation.

### 7.5 Relationship to the milestone roadmap

The numbered implementation milestones, their dependencies, deliverables, status, and acceptance gates are maintained in [Section 13: Milestone-based implementation plan](#13-milestone-based-implementation-plan). That roadmap is the execution plan; this section remains the technical design record for the output-mode, pagination, heading, and multilingual metadata decisions.

Do not mark the page redesign complete based only on source inspection or successful compilation. It is accepted only after generated PDFs demonstrate the physical and logical sequence in both output modes.

---

## 8. Bibliography scope and future redesign

> Historical 0.3.0 design record. The current inspection, implementation map,
> known limitations, API questions, and next-work plan are maintained in
> [`docs/modules/bibliography.md`](modules/bibliography.md).

### 8.1 What is in scope

- Author–date citations under NBR 10520:2023.
- Prose and parenthetical citation forms.
- An alphabetically ordered reference list formatted according to NBR 6023:2025.
- Common reference types required by the current academic-work and article examples.
- Reusable use of the bibliography feature in another user's document, including presentations.

### 8.2 What is explicitly out of scope

- Numeric citation style.
- Numeric reference-list ordering.
- Claims of complete support for every BibLaTeX entry type or every possible Hayagriva reference type before the type matrix has been tested.

NBR 10520:2023 permits both author–date and numeric systems. `quati-abnt` deliberately implements only author–date. This is a project scope choice, not a claim that ABNT prohibits numeric citations.

### 8.3 Redesign the conversion investigation tools with the bibliography work

The existing scripts were used to understand how BibLaTeX data is parsed into Hayagriva and then expressed through CSL. They are research tools, not a production build pipeline.

Keep them for now:

- `scripts/gen_prose_csl.py`;
- `scripts/haya_audit.sh`;
- `scripts/haya_inspect.sh`;
- `scripts/haya_render.sh`.

When bibliography work begins, redesign them together with a fixture corpus. Do not treat the current path issues or text-replacement approach as an enduring API. The future pipeline should be tested with structured metadata examples and expected rendered references, not only XML parsing or visual spot checks.

### 8.4 Required reference fixture matrix

At minimum, test:

- book;
- chapter/part of a book;
- journal article;
- conference paper/proceedings;
- thesis/dissertation/academic work;
- legislation;
- webpage or online resource;
- technical report;
- software or dataset where supported by the Hayagriva data model;
- missing place, publisher, date, issue, page range, author, editor, DOI, and URL;
- DOI and URL present together;
- access date present/absent;
- same-author same-year disambiguation;
- multiple authors and organizational authors;
- capitalization and language-sensitive title handling.

For each fixture, record the input data, Hayagriva interpretation, CSL branch, and expected formatted output. Only advertise the reference types with verified coverage.

---

## 9. Typst modernization target

The official Typst release list and documentation available on 27 December 2026 show **Typst 0.15.1** as the latest stable release. Version 0.15.0 was released on 15 June 2026 and 0.15.1 on 17 July 2026. Use 0.15.1 as the initial compatibility target for the 0.3.0 work; re-check the official release list before publishing if a later version appears.

Official sources:

- [Typst releases](https://github.com/typst/typst/releases)
- [Typst changelog](https://typst.app/docs/changelog/)
- [Typst 0.15.0 announcement](https://typst.app/blog/2026/typst-0.15)

### 9.1 Features to evaluate

| Typst capability | Relevance to `quati-abnt` | Action |
|---|---|---|
| Multiple bibliographies; bibliography `target`/`group` | Useful for documents and presentations with separate reference groups or multiple lists. | Evaluate during bibliography redesign. Do not force every document to use multiple lists. |
| Variable fonts | Could provide high-quality open typeface choices with fewer font files. | Optional exploration. Do not change the package's font defaults solely because the feature exists. |
| Multiple PDF standards | Potentially useful for PDF/A, PDF/UA, and other output requirements. | Evaluate as a build/export concern; do not claim accessibility or archival conformance without validation. |
| `within` selector | Helps query or style elements in a scoped context. | Use where it simplifies existing introspection/show-rule logic. |
| `divider` element | Gives thematic breaks semantic identity. | Consider for document separators and presentation elements; not a priority for ABNT formatting. |
| `path` type | Improves passing project-relative paths to package functions. | Evaluate for custom cataloging-page images and other assets. |
| `typst eval` | Supersedes older query-oriented CLI workflows. | Use in any future tooling that evaluates Typst expressions. |
| Convergence diagnostics | Makes difficult layout iteration problems easier to understand. | Use these diagnostics when testing page flow, footnotes, figures, and tables. |
| List alignment fixes | Relevant to contents, lists, and page-number alignment. | Recheck outlines, list of illustrations/tables, and multi-page lists after upgrade. |
| Footnote changes | Footnote links and separators have changed in the 0.15 series. | Re-render long and multi-page footnote fixtures. |

### 9.2 Native title semantics

The native Typst `title` element (available since Typst 0.14) should be used as the semantic document title. Its official documentation describes it as the main title element of the document. Use it once and retain custom helper functions for repeated visual title copies.

See [Typst title reference](https://typst.app/docs/reference/model/title/) and [document reference](https://typst.app/docs/reference/model/document/).


### 9.3 Naming document titles and element titles

The native Typst `title` element is the semantic main title of the document. In
`document_metadata`, store the work title under each language bundle's
`document_title` field; the bundle's `language` also applies to its abstract.
The standalone `print_title` helper retains its `main_title` parameter for
callers that render a title directly rather than from `document_metadata`.

Use `element_title` for the displayed title/name of a structural document
element, rather than `main_title`, `title`, or `heading`. This applies to
abstracts, acknowledgments, errata, the table of contents, lists of
illustrations and tables, appendixes, annexes, glossary and glossary-derived
lists, and the bibliography heading. For example:

```typst
#include_abstract(
  language_entry: (
    language: "pt-BR",
    document_title: (text: [Título], subtitle: none),
    abstract: (
      element_title: [RESUMO],
      body: [Texto do resumo.],
      keywords_title: [Palavras-chave],
      keywords: ("exemplo",),
    ),
  ),
  main_language: "pt-BR",
)

#include_appendix(
  element_title: [Instrumento de coleta de dados],
  label: <apêndice:instrumento>,
)[
  ...
]

#show: it => quati-abnt.bibliography.template(
  it,
  element_title: "Referências",
)
```

`element_title` describes the visible name supplied to a component; it does not
rename or replace Typst's semantic `heading` element. Implementations may use
`heading(...)` to create the structural heading or Typst's `outline(title: ...)`
for generated lists, and pass `element_title` to the corresponding native API.

This rule does not rename arguments required by Typst's own APIs. In particular,
`document(title: ...)`, `bibliography(title: ...)`, `outline(title: ...)`, and
the native `#title()` command retain their Typst-defined names and semantics.
The bibliography feature exposes `element_title` and forwards it to Typst's
native `bibliography(title: ...)` argument. Nor does this rule rename unrelated
domain fields such as a bibliographic record's `title`, a degree's grammatical
`title` forms, or the glossary package's `user-print-title` callback.

This naming distinction is a public API change for components that previously
accepted `main_title` for a structural element: callers must now use
`element_title`. The document's actual title is stored at `document_metadata.main_language.document_title`. Keep all
examples, metadata records, wrappers, and forwarded arguments synchronized
with the exported signatures.

### 9.4 Compatibility rule

A newer Typst feature is not automatically a reason to rewrite existing code. Adopt a feature when it:

- reduces hidden state or complexity;
- improves semantic structure or accessible output;
- addresses a real layout defect;
- enables a useful standalone feature API;
- improves build reproducibility or diagnostics.

Do not adopt experimental output features merely to advertise support. The 0.3.0 baseline is Typst 0.15.1, with dependency compatibility verified before release.

---

## 10. Examples, tests, and acceptance criteria

### 10.1 Keep populated examples

The populated example content is intentional. It demonstrates the expected structure and formatting choices to users. Keep it and use it to test integration across the whole template.

Examples are also part of the public usability surface: they should demonstrate how to create citations, references, footnotes, notes, figures, tables, quadros, appendices, annexes, and front-matter pages. A sample paragraph or sample illustration is not a defect merely because it is not the user's real content.

The examples must, however, be kept internally consistent with the API and current ABNT rules. For example, references to academic-work “chapters” should be converted to section terminology.

### 10.2 Test layers

1. **Public import tests:** import every public namespace through the package root and exercise its documented exports.
2. **Standalone feature tests:** compile bibliography and editorial notes without importing `article` or `academic_work`; also test footnotes and links independently.
3. **Composition tests:** use bibliography and notes inside a slide-like or custom page layout. This is a feature-composition fixture, not a third supported document template.
4. **Article integration test:** compile the populated article starter, including required metadata and abstracts.
5. **Academic-work integration test:** compile the populated academic-work starter in single-sided and duplex modes.
6. **Bibliography fixture tests:** verify each claimed reference type and edge case.
7. **PDF geometry checks:** verify A4 dimensions, margins, page numbers, CIP page sequence, caption and source spacing, and footnote alignment.
8. **Visual regression:** compare representative PDF pages after Typst or dependency upgrades.

### 10.3 Minimum acceptance criteria for 0.3.0

The 0.3.0 implementation should not be considered ready until:

- both starter templates compile using Typst 0.15.1 and their pinned dependencies;
- both starters use the aligned title API;
- academic-work headings and example references use section terminology, not chapter terminology;
- the cataloging-data page is placed correctly for electronic output and excluded from logical pagination;
- bibliography entries are left-aligned, single-spaced, unindented, and separated by one blank single-spaced line;
- each advertised CSL reference type has an expected-output fixture;
- footnotes use single spacing and have no gap between notes;
- illustration/table titles use single spacing, while source/legend formatting uses the correct smaller font and single spacing;
- `tabela` and `quadro` are separate semantic/layout paths with correct list behavior;
- the link default does not violate the black-text convention in ABNT templates;
- bibliography and editorial notes work without either document-template profile;
- the populated examples compile and serve as integration fixtures;
- no obsolete development-container configuration remains in the repository.

---

## 11. Repository housekeeping for 0.3.0

### Keep

- the single `quati-abnt` package and its root namespace;
- the `article` and `academic_work` starter directories;
- the existing module namespaces, evolving their dependencies and APIs;
- populated demonstration content;
- the CSL/Hayagriva investigation scripts until bibliography redesign;
- ordinary editor configuration that is not tied to the removed container workflow.

### Remove

- `.devcontainer/`;
- `compose.yml`;
- `README.dev.md`, which documents the no-longer-used development-container setup.

Remove those paths from the package and `utpm` exclusion lists in `typst.toml` as part of the cleanup. Keep the scripts excluded from the published package unless the packaging policy changes.

### Version references

The package metadata and starter imports should consistently use `0.3.0`:

- `typst.toml` package version;
- `template/article/packages.typ`;
- `template/academic_work/packages.typ`;
- README initialization and import examples.

Do not rewrite the investigation scripts just for the version bump.

---

## 12. Reference sources

### User-provided institutional guide

Universidade Federal de Juiz de Fora. Centro de Difusão do Conhecimento. *Manual de normalização para apresentação de trabalhos acadêmicos*. Juiz de Fora: UFJF, 2023. 66 p. Electronic document supplied with this repository review.

### Standards and supporting sources

- [ABNT NBR 14724:2024 — corrected version, 01 April 2025](https://vigilanciasanitaria.prefeitura.rio/wp-content/uploads/sites/84/2025/10/ABNT-NBR-14724-2025-informacao-e-documentacao-trabalho-academico.pdf). The 2024 edition replaces NBR 14724:2011; its corrected version incorporates Errata 1.
- [ABNT NBR 6023:2025](https://bkpsitecpsnew.blob.core.windows.net/uploadsitecps/sites/149/2025/05/Referencias-NBR-6023-2025.pdf). In particular, clause 6.3 defines left alignment, single spacing, and the blank line between references.
- [ABNT NBR 10520:2023](https://fmabc.br/admin/storage/base64-files/1730481143_ABNT_NBR10520_Atualizada_2023.pdf). Supports author–date and numeric calling systems; this package implements only author–date.
- [ABNT NBR 6028:2021](https://www.ufpb.br/secretariado/contents/documentos/2021_ABNT6028Resumo.pdf). Includes keyword presentation and recommended abstract word ranges.
- [ABNT NBR 6022:2018](https://www2.ufrb.edu.br/bcet/images/NBR_6022-2018.pdf). Clause 5.1.4 requires article submission and approval dates.
- [ABNT NBR 12225:2023](https://universidadeniltonlins.com.br/wp-content/uploads/2025/06/NBR12225_2023-Lombada.pdf), if spine output is added.
- [ABNT NBR 6034:2026](https://www.dinmedia.de/en/standard/abnt-nbr-6034/407015414), if index output is added.
- [Typst release history](https://github.com/typst/typst/releases) and [Typst changelog](https://typst.app/docs/changelog/).
- [Typst title reference](https://typst.app/docs/reference/model/title/) and [document reference](https://typst.app/docs/reference/model/document/).
- [Typst table reference](https://typst.app/docs/reference/model/table/) and [footnote reference](https://typst.app/docs/reference/model/footnote/).

The ABNT standards are copyrighted documents. This design records the relevant requirements and clause references; it does not reproduce the full standards. Before publication, verify whether the package or institution has access to the official current editions and corrigenda.

---

## 13. Milestone-based implementation plan

This section is the execution roadmap for the 0.3.0 redesign. It turns the design decisions and source audit above into reviewable delivery units. Milestones are ordered by dependency and acceptance evidence, not by calendar estimates. A milestone should normally be delivered as its own Git patch so that API changes, regressions, and review feedback remain attributable.

### 13.1 Roadmap summary and current status

| Milestone | Focus | Depends on | Status |
|---|---|---|---|
| M0 | Close and verify the Phase 0 baseline | Existing Phase 0 changes | **Complete — user confirmed all Phase 0 requirements are done** |
| M1 | Establish a reproducible build and test foundation | M0 | **Complete — local compilation and PDF review verified by the user** |
| M2 | Consolidate core heading semantics and multilingual metadata APIs | M1 | Implementation complete; local verification pending |
| M3 | Implement explicit digital/print output mode and pagination model | M1; coordinate with M2 where page headings are rendered | Planned |
| M4 | Make reusable feature modules independent of document profiles | M1 and the public API conventions from M2 | Planned |
| M5 | Complete ABNT presentation behavior for shared components and both profiles | M1, M2; use M3 pagination contracts and M4 feature boundaries | Planned |
| M6 | Redesign and verify the author–date bibliography pipeline | M1 and M4 | Planned |
| M7 | Full integration, documentation, regression verification, and release readiness | M2–M6 | Planned |

The intended dependency flow is:

```text
M0 -> M1
      | \
      |  +--> M4 ----+----> M5 ----+
      |       |      |             |
      |       +----> M6 -----------+--> M7
      +--> M2 -------+
      +--> M3 -------+
```

M2, M3, and M4 may proceed in parallel after M1 if their public contracts are agreed first. M5 and M6 may also proceed in parallel after their stated prerequisites. M7 is an integration gate and cannot be considered complete while any required milestone remains unaccepted.

The user has confirmed that all Phase 0 requirements are complete; M0 is recorded as Complete. M1 is also Complete: the user ran the local suite with Typst 0.15.1, confirmed all four compilation targets passed, supplied the generated PDFs, and the rendered outputs were visually reviewed. The verification details and one nonblocking example-content follow-up are recorded under M1 below.

### 13.2 Milestone delivery rules

A milestone is complete only when all of the following are true:

1. Its source and documentation changes are committed in a reviewable patch.
2. Its acceptance checks have been executed against the stated Typst baseline and dependencies.
3. Any visual requirement has been checked in generated PDFs, not inferred from source code.
4. The README, examples, API comments, and design specification agree with the implemented public API.
5. Known limitations are recorded instead of being silently treated as passed requirements.

Use these status labels consistently: **Planned**, **In progress**, **Blocked**, **Implemented — verification pending**, and **Complete**. A source edit alone is not enough to change a milestone to Complete.

### 13.3 M0 — Close and verify the Phase 0 baseline

**Objective:** Establish a trustworthy starting point before the larger redesign. Phase 0 source changes have been recorded, but the current repository has not yet been certified by compilation and rendered-output inspection.

**Scope and deliverables:**

- Confirm that the article starter calls the current `include_opening` API and that public exports match the imports used by both starters.
- Confirm the shared native Typst document-title usage and the distinction between `document_title` (the work's title) and `element_title` (the displayed name of a structural element).
- Confirm that `Seção` / `Subseção` terminology is reflected in the academic-work source and examples, without claiming that the shared heading redesign is already complete.
- Confirm the article appendix and annex labels are unique.
- Review the cataloging-page counting change to ensure it does not decrement or reset Typst's physical page counter.
- Verify the Phase 0 bibliography layout and CSL edits against their intended NBR 6023:2025 behavior.
- Record every remaining source-level or output-level discrepancy in this design register.

**Acceptance gate:**

- Both populated starters compile with the target Typst version and their declared dependencies.
- Every public import used by the starters resolves.
- No duplicate labels or stale structural-title parameter names remain in the examples.
- The academic-work cataloging-data page is unnumbered and follows the documented logical-count rule, while physical page order remains intact.
- The bibliography fixture demonstrates left alignment, single spacing, no first-line indentation, DOI/URL output, and the expected missing-data forms.
- A short verification record identifies the compiler/dependency versions and links or filenames for the generated PDFs.

**Exit condition:** The baseline is reproducible and its known behavior is captured. If compilation or PDF checks expose defects, fix them in M0 before using the baseline for later visual comparisons.

### 13.4 M1 — Establish the reproducible build and test foundation

**Objective:** Make later refactors verifiable through a repeatable local workflow. This project deliberately does not use GitHub Actions, hosted CI, Docker, Compose, or the removed development container. Validation is run by the developer on a local machine.

**Implementation delivered in this milestone:**

- `tooling/toolchain.json` records the Typst `0.15.1` baseline, the exact package versions referenced by the source and fixtures, the Python minimum, and the font families required by the populated examples.
- Exact package imports remain the dependency pin mechanism. Typst requires full package versions and caches versioned packages; the JSON file is an audit manifest checked against imports, not a second dependency resolver or a lockfile consumed by Typst.
- `scripts/check_dependencies.py` checks that the package's own manifest version and every package import in `src/`, `template/`, `tests/`, `docs/`, and `README.md` agree with `toolchain.json`.
- `scripts/test.py` checks the compiler and required fonts, stages the current source as a local package through Typst's `--package-path`, and compiles the fixtures into `build/phase-2/` (including M2 metadata fixtures and validation failures).
- `tests/fixtures/public_api.typ` exercises the root namespace and representative public exports.
- `tests/fixtures/reusable_features.typ` composes bibliography, editorial notes, footnotes, and links in a slide-like layout without importing `article` or `academic_work`.
- The populated article and academic-work starters remain end-to-end fixtures.
- `docs/development.md` documents prerequisites, local commands, exact pins, font discovery, generated outputs, and the dependency/compiler update procedure.
- `typst.toml` excludes development documentation, tooling, and test fixtures from the published package archive.

**Scope decisions:**

- This is a local/manual workflow only. Do not add GitHub Actions or any other hosted CI configuration.
- Do not reintroduce a container-based development environment.
- Do not create a separate package lock format. Keep full versions in Typst imports and audit them against `tooling/toolchain.json`.
- Do not bundle fonts. The current three Liberation families must be installed locally or exposed with `TYPST_FONT_PATHS`; the Typst-provided New Computer Modern families are recorded separately.
- Do not commit PDF baselines before a developer has reviewed and accepted their rendering. Compilation outputs and `verification.json` are written under the ignored `build/` directory.

**Acceptance gate:**

- `python3 scripts/check_dependencies.py` passes and detects a missing, extra, conflicting, or mismatched package pin.
- `python3 scripts/test.py` accepts only Typst `0.15.1`, checks required fonts, and stages the current source as the package under test rather than depending on a potentially stale published/cache copy.
- Both populated starters and the public API fixture compile.
- The custom/slide-like feature fixture compiles without either document profile.
- `build/phase-2/verification.json` records the exact compiler, Python, package pins, required fonts, successful output files, and expected metadata-validation failures.
- The documented workflow has no dependency on GitHub CI, containers, or a developer-specific container image.
- Generated PDFs have been manually reviewed before being designated visual baselines. A passing compile alone is not visual or ABNT conformance evidence.

**Verified status (2026-12-27): Complete.** The user ran `python3 scripts/check_dependencies.py` and `python3 scripts/test.py` locally. The dependency audit passed across 98 Typst files and four exact package versions. The local test runner confirmed Typst `0.15.1`, found all required system font families (`Liberation Serif`, `Liberation Sans`, and `Liberation Mono`), and successfully compiled all four targets using the local package path and deterministic creation timestamp `0`:

| Target | Pages | Output size | Visual review |
|---|---:|---:|---|
| `public_api.pdf` | 1 | 6,478 bytes | Compiled smoke fixture; no visible content is required |
| `reusable_features.pdf` | 2 | 30,843 bytes | Reviewed; the custom 16:9 layout renders bibliography, footnotes, and editorial notes without either document profile |
| `article.pdf` | 3 | 141,656 bytes | Reviewed; title, multilingual abstracts, author details, figures, footnotes, references, glossary, appendices, and acknowledgments render without obvious clipping or overlap |
| `academic_work.pdf` | 41 | 589,940 bytes | Reviewed; front matter, cataloging data, lists, contents, headings, notes, illustrations, quadro/table examples, long-table continuation, references, appendix, and annex render without obvious clipping or overlap |

The PDF metadata reports Typst `0.15.1`, A4 pages for the academic-work and article outputs, and 454 × 255 pt (16:9) pages for the reusable-features fixture. The deterministic timestamp appears in the PDF metadata as the Unix epoch, as intended.

**Nonblocking follow-up found during review:** the article example contains empty section headings for `Fundamentação teórica`, `Material e métodos`, `Resultados`, and `Considerações finais`. Compilation and layout are valid, so this does not block M1; however, because the examples are intended to teach document authoring, those sections should receive representative content in a later example-content pass (preferably M7 integration/documentation, or earlier if the article fixture is next revised).

**Review boundary:** this is a rendering and build-foundation review, not a certification of ABNT compliance. Typography, bibliography rules, pagination behavior, and institutional conventions remain subject to their dedicated milestones.

**Exit condition:** Any developer can run the documented local suite from a clean checkout, reproduce the four fixture PDFs with the pinned compiler/package set and recorded fonts, and retain the verification report for subsequent milestones.

### 13.5 M2 — Consolidate core headings and multilingual document metadata

**Status:** Implementation complete; local compiler verification pending.

**Objective:** Put shared document semantics in core and replace parallel title/abstract parameters with one coherent metadata contract.

**Scope and deliverables:**

- Move the shared `Seção` / `Subseção` supplements and common progressive-numbering semantics into the core/common heading layer. Remove duplicate semantic declarations from `article` and `academic_work`.
- Keep profile-specific presentation out of the shared semantic layer. In particular, academic-work page-start rules remain in `academic_work`; article headings must not inherit those page breaks.
- Define `document_metadata` with a `main_language` bundle and an ordered `foreign_languages` array containing bundles of the same shape. Each bundle carries `language`, `document_title`, and `abstract`.
- Keep `document_title` for the actual work title and use `element_title` for the visible name of an abstract, bibliography, glossary, appendix, annex, list, or other structural element. Keep Typst-native `title` and `heading` arguments unchanged.
- The language tag belongs to the bundle and applies to both its `document_title` and `abstract`. The abstract carries `element_title`, `body`, `keywords_title`, and `keywords`; a foreign title and its abstract cannot drift into separate arrays or ordering.
- The supported language-tag subset is `language[-Script][-REGION]`, with two-letter ISO 3166-1 region codes only; numeric regions, extensions, variants, and private-use subtags are outside the current API.
- The semantic Typst document title and base language are set from `main_language`. One `print_title` function renders all visible main- and foreign-language title copies and selects the language treatment by comparing canonical language tags.
- The article profile renders foreign-language titles at the article opening. The academic-work profile renders foreign-language titles on its title page; cover, approval, and cataloging pages render the main-language title only.
- Validation rejects missing/empty bundle fields, invalid language tags, duplicate bundle languages, empty abstract content/labels/keywords, and a missing foreign-language bundle in academic work.
- Both populated starters, public API examples, README instructions, component documentation, and local compile fixtures use the shared language-bundle contract.

**Acceptance gate:**

- Both starters compile with the new shared metadata contract.
- Headings and generated outlines use the same level-1/level-2 terminology in both profiles.
- Article pagination remains unchanged by shared heading semantics; academic-work page-start behavior remains profile-owned.
- Tests cover a main-language bundle; zero, one, and multiple foreign-language bundles; paired title/abstract ordering; missing bundle fields; empty titles and abstract content; invalid tags including unsupported numeric regions; duplicate bundle languages; and profile-specific requirements for foreign-language bundles.
- Repeated visual title copies are rendered without duplicating the semantic document title.
- All structural element APIs use `element_title`; the actual work-title data is stored under `document_title`.

**Exit condition:** Heading terminology and multilingual title/abstract data have one documented core contract consumed by both profiles.

### 13.6 M3 — Implement explicit output mode and deterministic pagination

**Objective:** Preserve the existing digital-versus-print choice while making physical page position, logical pagination, and visible numbering independent and testable.

**Scope and deliverables:**

- Add `output_mode: "digital" | "print"` to the academic-work template. `digital` is the default and maps to the existing all-anverso behavior; `print` maps to alternating anverso/verso behavior.
- Retain `should_consider_only_odd_pages` as a compatibility adapter during migration: `true` maps to `digital`; `false` maps to `print`. Define an explicit error or precedence when both old and new parameters are supplied. Remove the old parameter only in a deliberate documented breaking change.
- Model every emitted PDF page using three separate values: physical page index, logical page number (or none), and visible-number flag. Physical index must remain Typst's native monotonic page position.
- Assign explicit page roles: cover, title page, cataloging data, other pre-textual pages, textual pages, post-textual pages, and inserted blank parity pages.
- Implement the page-role policy already specified in Section 7.2, including the digital and print placement of cataloging data and its UFJF logical-count exclusion.
- Derive recto/verso, mirrored margins, parity blank insertion, and page-number side from physical position. Derive displayed numbers only from logical pagination. Hiding a number must not suppress counting; excluding a page must not alter physical parity.
- Keep the output-mode choice scoped to academic work. Do not make it a third document profile or silently apply duplex behavior to articles.
- Update examples, comments, and documentation to show `output_mode`; explain migration from the boolean.

**Acceptance gate:**

- The complete page-role sequence in Section 7.2 is compiled in both output modes.
- Tests assert physical index, physical side, logical number, and number visibility independently for every page role.
- Digital PDFs use fixed left/right margins and treat every page as anverso.
- Print PDFs alternate physical sides, mirror inner/outer margins, place page numbers on the correct side, and insert blank pages only when required to start primary sections on anverso.
- The cover and cataloging page do not advance logical pagination under the agreed policy; pre-textual pages that are counted but unnumbered still advance it.
- The first textual page, references, appendices, and annexes display the correct logical sequence.
- Legacy boolean-only calls continue to produce the previous corresponding behavior during the compatibility period.

**Exit condition:** Digital and print page geometry and logical numbering are demonstrated by generated PDFs, not only by successful compilation.

### 13.7 M4 — Make reusable features independent of document profiles

**Objective:** Ensure that users can compose features in custom documents and slides without inheriting article or academic-work layout.

**Scope and deliverables:**

- Audit `bibliography`, `footnote`, `note` (editorial notes), `link`, glossary support, figures, tables/quadros, and equations for imports or hidden state that require `common.template`, `article`, or `academic_work` initialization.
- Give each feature a documented local default and explicit options only for genuine variation (for example visibility, font family/size, separator, link color, or placement where necessary). Do not introduce broad `strict` / `institutional` / `custom` profiles or expose every internal style variable.
- Ensure show rules are scoped to the feature's behavior and do not reset page geometry, margins, document numbering, or unrelated typography.
- Separate reusable semantic constructors from profile-specific presentation wrappers where the current API combines them.
- Keep sequential state only where the feature genuinely needs it; do not use shared state merely as a hidden configuration channel.
- Make editorial notes safe for long and multi-page content; decide how breakability and clipping work in a slide-like layout.
- Document public exports in each module's `lib.typ` and the package README/API examples.

**Acceptance gate:**

- Each feature's standalone fixture compiles without either profile namespace.
- A slide-like fixture composes bibliography, editorial notes, footnotes, and links without acquiring A4 margins, academic-work page numbering, or article opening rules.
- A feature's documented options are sufficient for the fixture; no undocumented global state initialization is needed.
- Importing or enabling one feature does not unexpectedly alter unrelated components.
- Public exports and examples match function signatures.

**Exit condition:** Reusable features are independently composable capabilities, not modules that only work after a profile has initialized hidden state.

### 13.8 M5 — Complete ABNT presentation behavior in shared components and profiles

**Objective:** Resolve the outstanding formatting defects and ensure that shared components implement the standards consistently while profile-specific requirements remain in the two supported templates.

**Scope and deliverables:**

- Separate line leading, paragraph spacing, heading spacing, and block spacing in the common style implementation.
- Correct footnote spacing/indentation and block-quotation indentation while preserving the UFJF 4 cm quotation offset and smaller single-spaced text.
- Apply single line spacing to illustration/table titles at ordinary body size; apply the appropriate smaller size and single spacing to sources/legends.
- Correct appendix/annex heading centering and number/title spacing.
- Correct the IBGE-oriented `tabela` formatter: boundary/header rules only, intentional per-column alignment, and no automatic shrinking of all cell content without justification.
- Formalize `quadro` as an illustration semantic path, separate from `tabela`; verify counters, captions, source/notes, and list-of-illustrations/list-of-tables behavior.
- Default links and citations to black/inherited text color in the ABNT profiles while retaining the existing explicit color option.
- Add article submission and approval dates to structured article metadata and render them according to NBR 6022:2018.
- Validate abstract paragraph/keyword behavior and word-count recommendations as warnings, with distinct recommended ranges for article and academic work.
- Review the cover, title page, approval page, cataloging page, lists, outlines, captions, and page-number geometry against the ABNT/UFJF decisions in Sections 3–5.

**Acceptance gate:**

- Component fixtures demonstrate the expected paragraph, heading, footnote, quote, figure, table, and quadro behavior.
- A numeric `tabela` and a textual `quadro` are visually and semantically distinct and appear in the correct lists.
- Abstract validation warns on recommended word-count deviations without rejecting content solely for that reason.
- Article submission and approval dates are represented and rendered; absent required dates produce a clear validation failure or explicit incomplete-metadata warning as decided in the API.
- Each item is mapped to its ABNT clause or UFJF convention in the compliance matrix, and the rendered fixture is checked.

**Exit condition:** The common presentation components and profile-specific pages meet the documented requirement matrix, with deviations and recommendations identified honestly.

### 13.9 M6 — Redesign and verify the author–date bibliography pipeline

**Objective:** Replace exploratory assumptions and fragile CSL edits with a tested BibLaTeX → Hayagriva → CSL → Typst bibliography workflow.

**Scope and deliverables:**

- Keep author–date citations and alphabetical reference ordering as the supported system. Numeric citation style and numeric reference ordering remain explicitly out of scope.
- Revisit `gen_prose_csl.py` and the Hayagriva audit/inspection/render scripts as a connected investigation and generation toolchain. Use XML-aware CSL transformations and assertions rather than blind string replacement.
- Document which BibLaTeX fields/entry types Hayagriva preserves, transforms, or cannot represent. Do not promise unsupported reference types.
- Rebuild the CSL macros for author/editor names, title/container title, edition, publication place/publisher, dates, volume/issue/pages, DOI, URL, access date, and missing-data fallbacks according to NBR 6023:2025.
- Ensure that DOI/URL/access-date selection cannot suppress the only available identifier and that every reference-type branch emits the identifiers it is meant to support.
- Implement and test the author–date citation edge cases under NBR 10520:2023, including multiple works, multiple authors, same-author/same-year suffixes, organizational authors, and citation of citation where supported.
- Forward `element_title` to Typst's native bibliography title argument without exposing Typst's `title` parameter as the package's structural-element API.
- Evaluate Typst multiple-bibliography `target`/`group` support as an optional capability for custom documents and presentations. Do not make multiple bibliographies mandatory for article or academic-work profiles.
- Build the reference fixture matrix in Section 8.4 and record expected output for every advertised reference type.

**Acceptance gate:**

- Every fixture records its source data, Hayagriva result, CSL path/branch, and expected formatted reference.
- The generated CSL files parse as valid XML and pass transformation assertions.
- DOI, URL, and access-date combinations are verified for every supported reference type.
- Missing place/publisher/date and other missing-data cases use forms allowed by NBR 6023:2025.
- Citation formatting and reference ordering match the author–date scope; no numeric citation behavior is documented as supported.
- Bibliography works in the academic-work profile, article profile, and standalone/custom-document fixture.

**Exit condition:** The supported reference coverage is evidence-based and reproducible; unsupported inputs are documented rather than silently misformatted.

### 13.10 M7 — Full integration, documentation, and release readiness

**Objective:** Demonstrate that the redesigned capabilities work together in both supported templates and independently in custom documents, and that users can follow the documentation without relying on historical assumptions.

**Scope and deliverables:**

- Compile the populated `article` and `academic_work` starters with the pinned Typst/dependency set.
- Compile standalone and slide-like feature fixtures, including bibliography and editorial notes without either profile.
- Compile academic work in both `digital` and `print` modes and verify the full physical/logical page matrix.
- Run bibliography fixtures for every advertised reference type and citation edge case.
- Run PDF geometry checks for paper size, margins, page number position, page parity, caption spacing, footnote alignment, and page-role sequence.
- Run visual regression on representative pages from front matter, body, figures, tables, quadros, bibliography, appendices, and annexes.
- Update README, API examples, package template instructions, design specification, and the implementation register. Ensure examples use the final public names (`quati-abnt`, `main_language`, `foreign_languages`, `document_title`, and `element_title`) and the final output-mode API.
- Publish a compliance matrix that distinguishes mandatory ABNT requirements, UFJF conventions, project conventions, optional recommendations, and verified test evidence.
- Record remaining limitations before declaring release readiness.

**Acceptance gate:**

- All required compile, fixture, and PDF checks pass on the pinned toolchain.
- Both supported templates compile, and reusable features compile outside both templates.
- Digital and print academic-work output passes the page-role assertions.
- No known P0/P1 issue remains without an explicit accepted limitation.
- Documentation and examples match the tested public API.
- The package archive contains the intended source/templates and excludes development-only files according to `typst.toml`.

**Exit condition:** The 0.3.0 redesign is release-ready only after M7 evidence is recorded. If a test cannot be run, the corresponding requirement remains unverified and the release note must say so.

### 13.11 Explicitly out of scope for this roadmap

- Numeric citation style and numeric bibliography ordering.
- A third document profile, including a presentation/slides, report, or research-project template. Reusable features may be composed in such user documents, but the package will formally support only `article` and `academic_work` templates.
- Splitting the repository into separately published Typst packages.
- Three broad configuration presets such as `strict`, `institutional`, and `custom`.
- Requiring proprietary Microsoft fonts or managing their distribution.
- Reintroducing the removed development container as a required workflow.
- Rewriting the bibliography investigation scripts before M6; until then, retain them as exploratory tools.

### 13.12 How to maintain this roadmap

When a milestone begins, change its status in Section 13.1 to **In progress** and identify the patch or commit implementing it. When source work is finished but compilation or PDF evidence is incomplete, use **Implemented — verification pending**. Mark it **Complete** only after its acceptance gate passes, and add a concise result to the change log. If implementation reveals that a design decision must change, update the relevant design section and the milestone acceptance criteria in the same patch. Do not use this plan as a substitute for the ABNT/UFJF compliance matrix or for rendered-PDF evidence.

---

## 14. Change log for this specification

- Consolidates the 0.3.0 architectural direction and scope.
- Records that the reusable modules must work independently of the two document templates.
- Limits supported document templates to `article` and `academic_work`.
- Confirms one package, one publication stream, and no package split.
- Defines the UFJF manual as a compatible second-level convention source, not as an authority over later ABNT editions.
- Corrects the distinction between `tabelas` and `quadros`.
- Explicitly excludes numeric citation style.
- Keeps semantic document-title metadata separate from visual rendering and uses one language-aware `print_title` function for every visible title copy.
- Preserves filled examples and defers bibliography script redesign to the bibliography workstream.
- Removes the unused development-container workflow.
- Adds a milestone-based implementation roadmap (M0–M7) with dependencies, deliverables, acceptance gates, statuses, and explicit out-of-scope items.

- Follow-up planning: restored the required kebab-case public import alias `quati-abnt`; documented the digital/print output-mode migration, an explicit physical/logical/visible pagination model, core-owned section terminology, and structured multilingual title/abstract metadata.
- Title-rendering follow-up: replaced the separate main/foreign title helpers with one `print_title` API that compares canonical language tags against `main_language` and delegates foreign-language treatment to `foreign_text`.
- Phase 0 implementation: aligned article and academic-work document-title metadata; corrected academic-work section terminology; fixed cataloging-page logical counting; corrected bibliography paragraph alignment/indentation and shared NBR 6023:2025 CSL macros; fixed the article appendix label; and replaced the obsolete TODO roadmap with this implementation register.


### Validation helpers do not produce document content

All `require_*` helpers are assertion-only: successful validation returns `none`,
not the validated value. Typst joins the values of expressions in a code block,
so returning a string, content block, or dictionary from a standalone validation
call can leak visible text, duplicate content, or corrupt a function's intended
return value. The language-tag parser exposed this when `require_string` returned
the input string and the function then returned a dictionary: Typst attempted to
join the string and dictionary. The term lookup component now validates its result
and explicitly returns the original content afterward. A component that needs to
return validated data must always do the same.

### Public API validation contract

All public configuration arguments follow the Typst named-argument rule:
parameters intended to be named have a default in the signature. A required
configuration value uses `: none` as a syntactic sentinel and is rejected by
an explicit validator at function entry with the argument name and reason.
Defaults are reserved for genuinely optional settings. Supplied optional
values are still validated for type, allowed values, and applicable range or
structure constraints. Every public API validates all configuration arguments
before using them. Nested dictionaries have explicit required/allowed-field
schemas; required fields, field value types, enumerated values, and unknown keys
are checked so misspellings fail at the API boundary. Diagnostic messages name
the argument or nested field and explain the corrective action. The local test
runner audits named-parameter signatures across public module functions and
compiles intentional invalid-input fixtures; only a trailing content-block
argument remains positional.

A final Typst content-block parameter remains required positional/trailing
content, because this is the idiomatic block composition syntax. It is not a
configuration option; it is supplied as `#component(...)[content]`.

The standalone `foreign_text` API defaults `language_tag` to `"en-US"`; callers
may override it for passages in another language. The article opening and the shared abstract renderer
own language tagging and foreign-language emphasis for translated titles and
abstracts. Template authors must not manually apply `#emph`, `#text(lang: ...)`,
or `#foreign_text` to those metadata values.


### Public API validation hardening

- Standardized invalid-argument failures through the shared `fail_argument` and `require_*` helpers; remaining direct panics in public validation paths were removed.
- Added field-level validation for stroke dictionaries, note prefixes, glossary entries, terms, people, institutions, approval dates, and academic-work title/approval metadata. Unknown nested keys and invalid optional values now produce argument-specific diagnostics.
- Added a local source-level signature audit for 62 public module functions. Every configuration argument is named and has a default; only the final Typst content-block argument remains positional.
- The abstract renderer owns language tagging and foreign-language emphasis for abstracts. The shared `print_title` renderer makes the corresponding language decision for all title metadata by comparing the title bundle's language with `main_language`. Examples must not manually wrap those fields in `#emph`, `#text(lang: ...)`, or `#foreign_text`. Standalone `foreign_text` defaults to `language_tag: "en-US"` and accepts an explicit override.
- Added expected-failure fixtures for invalid glossary fields, academic author gender, note fill/stroke values, and approval-date fields.
- Verification in the current build environment: dependency/font audit and Python source-level checks pass; Typst compilation remains pending because the CLI is not installed here.

- API-validation follow-up: required named parameters use `none` sentinels and fail with argument-path diagnostics; nested schemas reject unknown keys; optional values are validated; standalone `foreign_text` defaults to `language_tag: "en-US"` and accepts overrides; opening/abstract components apply language-aware emphasis internally. The local suite now includes 20 invalid API fixtures, including invalid width types/ranges.


### Template and foreign-text calling convention

- Every document `template` function declares `doc` as its first positional parameter. All template configuration remains named and must have a default in the Typst signature. Call templates as `template(doc, option: value)`, never as `template(doc: doc)`.
- `foreign_text` declares its content block (`it`) as its first positional parameter and `language_tag: "en-US"` as an optional named parameter. English passages can use `#foreign_text[passage]`; other languages pass an explicit `language_tag`. This ordering is required so the trailing Typst content block binds to the body rather than being confused with the language setting.
- The regression suite compiles a default-language `foreign_text` fixture and uses positional `doc` calls for every template wrapper.

### Typst dictionary membership

When validating dictionaries, use Typst's key-membership operator (`key in
 dictionary`). Typst dictionaries have no `.has()` method. Keep content
introspection distinct: supported content-field checks are not dictionary key
checks. The development test runner rejects dictionary-style `.has()` calls.

- Note-prefix validation follow-up: `validate_note_prefixes` is assertion-only and returns `none` for both omitted and supplied prefix arrays. Returning `()` or the original array from a standalone validator call would leak that array into Typst's implicit code-block join, causing `cannot join array with content` in note components. Added a positive compilation fixture for omitted prefixes, multiple prefixes, and status-note composition.


### Validation return contract

All public `require_*` and `validate_*` functions are assertion-only: they validate their inputs, raise an argument-specific error on failure, and return `none` on success. They must not return the validated dictionary, array, string, or content. A caller that needs a transformed value must use a separately named parser/normalizer and bind its return value explicitly (for example, `let parsed_language = parse_language_tag(...)`). This prevents standalone validation expressions from leaking non-content values into Typst's implicit block join.

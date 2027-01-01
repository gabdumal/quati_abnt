# Bibliography: NBR 6023:2025 and the BibLaTeX pipeline

This guide records the normative decisions and implementation constraints for
Quati's bibliography formatter. The first implementation tranche is exercised
by `reference_rules.typ`, `reference_rules.bib`, and
`src/bibliography/bibliography_style.csl`. It is not a substitute for the
standard or a declaration of complete ABNT compliance.

## Normative source and project policy

The primary source is **ABNT NBR 6023:2025, Informação e documentação —
Referências — Elaboração**, third edition, published on 21 May 2025. The
relevant structure is:

- Section 6: general presentation rules.
- Section 7: reference models by document type.
- Section 8: transcription of bibliographic elements.
- Section 9: ordering.

The project uses the following interpretation policy:

1. The user supplies the bibliographic data in BibLaTeX and remains responsible
   for its factual accuracy and completeness. The formatter does not edit,
   validate, repair, or enrich the source bibliography.
2. For each document model, the formatter emits the available elements that
   the model allows, including available complementary elements. It does not
   emit fields merely because they happen to exist in BibLaTeX when they do
   not belong in that model.
3. Quati does not apply §6.8 as a collection-wide data-entry policy. The
   user chooses complementary elements independently for each BibLaTeX entry.
   When an entered field is permitted by that document model and survives the
   Hayagriva conversion, the formatter must render it; it must not suppress the
   field because another entry of the same type omits it. This is an intentional
   product boundary, not a validation failure.
4. A missing required element is never invented. If the standard prescribes a
   literal substitute for that circumstance, use it; otherwise omit the
   unavailable element and let adjacent punctuation collapse.
5. Punctuation belongs to the CSL output and must be conditional on the
   presence of the elements it separates. Missing values must not leave
   duplicate punctuation, empty parentheses, dangling delimiters, or extra
   spaces.
6. Paragraph alignment, indentation, line spacing, and the blank line between
   entries belong to Typst's bibliography module and profiles, not to CSL.
   In particular, CSL `entry-spacing` is not the project's spacing authority.

### General rules that affect implementation

| NBR 6023:2025 | Rule | Implementation responsibility |
| --- | --- | --- |
| 4.1–4.2 | Essential elements identify the document; complementary elements improve its identification. | Drives the per-model element matrix below. |
| 6.1 | Essential and complementary elements must follow a standardized sequence. | CSL variable order and groups. |
| 6.2 | Each reference follows the element sequence in the applicable Section 7/8 model. | Model-specific CSL branches; do not use one generic order for every type. |
| 6.3 | References are left-aligned, single-spaced, with one blank single-spaced line between entries. | Typst (`show bibliography` and active profile), not CSL. |
| 6.4 | Punctuation must be uniform. | CSL delimiters and conditional groups. |
| 6.5 | Essential elements must reflect the document. | Source-data responsibility; formatter must not fabricate them. |
| 6.6 | Online references include the availability statement and access date, subject to the clause's stated exceptions. | CSL when `URL` and `accessed` are available; the access date is rendered as day, abbreviated month, and year separated by spaces. Missing-date behavior is tested separately. |
| 6.7 | Use uniform typographic emphasis for titles. When responsibility is unknown and the title becomes the entry, the special capitalization rules in §§6.7 and 8.2.1 apply. | CSL can apply uniform emphasis and conditionally remove title emphasis for title-led entries. The exact initial-article capitalization in §8.2.1 is a separate technical limitation documented below. |
| 6.8 | When complementary elements are adopted, include them in every reference of the same document type. | Quati deliberately leaves the choice of optional fields to the user per entry. Every supplied field allowed by the model is rendered when available; no collection-wide consistency validation or suppression is performed. This product policy means the output does not claim conformity with §6.8's cross-entry uniformity condition. |
| 6.9 | Omitted cases are resolved using the current cataloguing code. | Not encoded as a universal CSL fallback; a specific cataloguing decision must be documented when relevant. |
| 6.10 | Abbreviations follow Annex B and are exclusive to references. | CSL terms and abbreviations; test locale-sensitive output. |
| 9.1 | Alphabetical ordering. | CSL sort configuration, subject to processor behavior. |
| 9.2 | Numeric ordering by first citation. | Not implemented by the current project. |

The project-level spacing implementation is documented in
[`project.md`](project.md). The spacing is currently set by the shared
bibliography `show` rule and profile values; do not add CSL spacing settings to
compensate for Typst layout.

## Section 7 reference-model matrix

The first column below records the **essential elements** expressly required by
that model. Qualifiers such as “if any”, “when present”, and “if identified”
remain conditional: they mean “include this element when it exists”, not “invent
it”. The complementary-elements column records examples and specific additions
mentioned in the standard. It is not an exhaustive field whitelist; other
complementary facts may be included when the model permits them, they are
present in the BibLaTeX record, and Hayagriva exposes them to CSL.

“Optional” does not mean that a value can be printed anywhere. A complementary
element is printed only in the position and form allowed by its model. The user
chooses optional fields per entry; Quati renders every supplied field the model
permits and does not infer a list-wide choice or suppress a field because it is
absent from another entry.

| Clause | Essential elements (required by the model) | Complementary / conditional elements and model-specific rules |
| --- | --- | --- |
| 7.1.1 | Author; title; subtitle if present; edition if present; place; publisher; publication date. | Translation and translator; physical extent and dimensions; series/collection and number; bibliography/page references; ISBN; original title; DOI and online availability/access details when applicable. |
| 7.1.2 | Author; title; subtitle if present; deposit year; work type; degree and course in parentheses; academic affiliation; place; presentation/defense date. | Advisor; total pages/leaves; printed/electronic-version note and other details identifying the academic work. |
| 7.2.1 | The applicable 7.1.1 or 7.1.2 elements, plus description of the electronic/physical support (e.g. CD, DVD, pen drive, e-book, Blu-ray). | Medium-specific detail such as number of discs/files and extent; other identifying details. |
| 7.2.2 | The applicable 7.1 model plus online availability and access date under §6.6. | DOI and other details such as access time, when relevant and supplied. |
| 7.3 | Author and title of the part; `In:` or `Separata de:`; complete reference to the monograph as a whole; physical description/locator of the part at the end. | ISBN; volume, chapter, part, and other locators; further details that identify the part or the host work. |
| 7.4 | The 7.3 structure plus description of the electronic medium; for online consultation, §6.6. | DOI and other available details identifying the electronic part. |
| 7.5 | Sender (author); title or designation (e.g. `[Correspondência]`); recipient if any, introduced by `Destinatário:`; place; date; physical description/type. | Whether the correspondence is signed/autographed and other identifying details. |
| 7.6 | The 7.5 structure plus electronic-medium description; for online documents with an available address, §6.6. | The norm exempts messages/documents whose electronic address is unavailable from the URL/access wording in §6.6. |
| 7.7.1 | Periodical title and subtitle if present; place; publisher; beginning and ending publication dates, when an ending date exists. | ISSN; periodicity; title absorbed/succeeded; accumulated index and other collection-identification notes. |
| 7.7.2 | 7.7.1 elements plus DOI if any and electronic-medium description; §6.6 for online publications. | ISSN and version distinction (online/print); periodicity; difference between print and online publication periods; DOI. |
| 7.7.3 | Periodical title and subtitle if present; place; publisher; beginning/end publication dates when applicable; period consulted. | No additional complementary field is mandated by this model; retain relevant identification detail only where the general rules allow it. |
| 7.7.4 | Periodical title and subtitle if present; place; publisher; year and/or volume if present; issue/fascicle number if present; publication period/date. | A supplement, special issue, or similar designation shown in the publication is placed after the publication date; explanatory supplement title/content may follow. ISSN is complementary. |
| 7.7.5 | Part author; article/matter title and subtitle if present; periodical title and subtitle if present; place; year and/or volume; issue/edition if any; tome if any; initial and final pages; publication date/period. | Interviewers and other responsibilities; supplement designation; DOI/URL/access data for online sources, under the corresponding electronic model. |
| 7.7.6 | 7.7.5 elements plus DOI if any and electronic-medium description; §6.6 for online articles. | Additional responsibility, supplements, and other identification details available for the item. |
| 7.7.7 | Author; article/matter title and subtitle if present; newspaper title and subtitle if present; place; year and/or volume; number if any; publication date; section/notebook/part and pagination. | If there is no section/notebook/part, pagination precedes the date. Interviewer and other identifying responsibilities may be added. |
| 7.7.8 | 7.7.7 elements plus DOI if any and electronic-medium description; §6.6 for online newspaper items. | Section, notebook, and pagination remain in the 7.7.7 order; additional identifying responsibilities may be included. |
| 7.8.1 | Event name; event number if any; year and place (city) of occurrence if available; document title; publication place, publisher, and date. | Event acronyms, theme, physical extent, bibliography, and other details identifying the published proceedings. |
| 7.8.2 | Event name; event number if any; year and place of occurrence if available; document title; data of the periodical publication. | Supplement designation, theme, volume/issue and other periodical details, in the position shown by the model. |
| 7.8.3 | 7.8.1 or 7.8.2 structure plus DOI if any and electronic-medium description; §6.6 for online events. | Event acronym/theme and other supplied identification detail. |
| 7.8.4 (work presented only) | The standard recommends this order for work that was only presented: author; title; subtitle if present; presentation date. | This is a recommendation for work not published in proceedings, not a substitute for the published-part models below. |
| 7.8.4.1 | Part author and work title; `In:`; event name, event number if any, year/place of occurrence; document title; publication place, publisher, publication date; initial/final pages. | Theme, thematic axis, references, URL/access date, and other detail identifying the contribution/proceedings. |
| 7.8.4.2 | Part author/title; periodical title/subtitle; place; year/volume; issue/edition; tome if any; pages; publication date/period; note identifying the event (name, number, year, place). | Theme, thematic axis, references and other identifying details. This event-identification note is part of this model's required structure, not a generic optional note. |
| 7.8.5 | 7.8.4.1 or 7.8.4.2 elements plus electronic-medium description and DOI if any; §6.6 for online items. | Other details identifying the electronic contribution. |
| 7.9 | Inventor/author; title; depositor and/or holder, plus attorney if any; patent number; filing date; grant date if any. | Patent classification and other technical identification data. |
| 7.10 | 7.9 elements plus electronic-medium description; §6.6 when the patent was consulted online. | DOI or other identifiers and technical details when applicable and supplied. |
| 7.11.1 | Jurisdiction/issuing entity; epigraph (act type, number, signature date); ementa; publication data. | Organization/editorial responsibility; procedural/bill number; notes identifying the legislative process. Long epigraph/ementa may be shortened only with ellipses in square brackets and without changing meaning. |
| 7.11.2 | 7.11.1 elements plus electronic-medium description; §6.6 for online legislation. | Additional process identifiers and notes identifying the act; preserve the exact legal designation and official publication data. |
| 7.11.3 | Jurisdiction in uppercase; court/tribunal; court division/region if any; document type; process number if any; ementa if any; court unit; rapporteur if any, introduced by `Relator`; judgment date if any, introduced by `julgado em`; publication data. | Notes such as unanimous decision, winning/dissenting vote; parties and other case details where supplied. |
| 7.11.4 | 7.11.3 elements plus electronic-medium description; §6.6 for online jurisprudence. | If the consulted source is not official, highlight the type of act; additional decision notes may be included. |
| 7.11.5 | Jurisdiction or entity heading in uppercase; epigraph (type, number, signature date); ementa; publication data. | At the end, notes may identify corrections, ratifications, amendments, revocations, constitutional review, validity, effectiveness, consolidation, or updating. |
| 7.11.6 | 7.11.5 elements plus electronic-medium description; §6.6 for online acts. | The same final notes as 7.11.5; if the source is not official, highlight the type of act. |
| 7.12 | Jurisdiction; registry/issuing authority; document type and identifier with required emphasis; registration date introduced by `Registro em:`. | Registry book/volume/folio/entry number and other identifying facts, such as date of birth. |
| 7.13.1 | Title; director and/or producer; place; production/distribution company; date; support specification in physical units. | Transcribe director, producer, place and company when they appear on the document. Cast, screenplay, photography, duration, sound, color, film format and number of reels are further identifying details. |
| 7.13.2 | 7.13.1 elements plus electronic-medium description; §6.6 for online audiovisual items. | Cast, screenplay, production roles, duration, format and other supplied audiovisual details. |
| 7.13.3 | Title; responsibility names (creator/composer/performer/reader and others, as shown); place; record label; date; support specification. For an audiobook, the book author precedes the title when present. | Conductor, orchestra, choir, individual performers, duration, number/type of media and technical support details. |
| 7.13.4 | Part title; performer; composer of the part/track, as shown; `In:` plus the complete whole sound-document reference; track or another locator at the end. For audiobooks, the book author precedes the part title when present. | Duration, side, track and other locators that refine the part. |
| 7.13.5 | 7.13.3 or 7.13.4 structure plus electronic-medium description; §6.6 for online sound documents. | Podcast label, duration, contributors, interviewers and other identifying sound-document metadata. |
| 7.14.1 | Composer; title; intended instrument if not already in title; place; editor; date; physical description. | Further identifying information about the score, collection/archive or edition. |
| 7.14.2 | 7.14.1 elements plus electronic-medium description; §6.6 for online scores. | Digital archive/acervo and other electronic identification data. |
| 7.15 | Author; title; date; support specification. For a work of art without a title, use `[Sem título]`. | Technique, color, dimensions, provenance, collection, physical condition and other visual-object details. The specific `[Sem título]` instruction is for works of art without a title. |
| 7.16 | 7.15 elements plus electronic-medium description; §6.6 for online items. | Pixel dimensions, file size, resolution, color model, file format and other digital image details. |
| 7.17 | Author; title and subtitle if present; place; publisher; publication date; physical description; scale if any. | Projection, datum, latitude/longitude, sheet, flight date, satellite/sensor, geographic coverage, image dimensions and other cartographic metadata. |
| 7.18 | 7.17 elements plus electronic-medium description; §6.6 for online items. | File format/size, pixel dimensions, sensor, coordinates, projection, datum, sheet and other digital cartographic details. |
| 7.19 | Creator/inventor; title or, if absent, a designation assigned in square brackets; place if any; producer/manufacturer if any; date; three-dimensional physical specification. | Original/copy status, provenance, collection, exhibition history, original title and descriptive details. Unlike 7.15, the model permits an assigned designation rather than requiring the literal `[Sem título]`. |
| 7.20 | Author; title of the information/service/product; version/edition if any; place if any; date; electronic-medium description. E-mail correspondence follows 7.6. | Maintainer/organization, software/platform/version details and other identifying facts. For online items, URL and access date follow §6.6 when an address is available. |

This matrix is a planning aid. Before implementing an individual output branch,
check the complete wording, examples, notes, and element order of that clause.
The complementary column summarizes examples and explicit model guidance; it
is not a closed list. A BibLaTeX type does not uniquely identify an ABNT model,
and the Hayagriva conversion can erase distinctions needed to choose one.


## Section 8 transcription rules and conditional output

These rules apply across the Section 7 models when the corresponding element
is present:

| Clause | Rule to account for | Implementation concern |
| --- | --- | --- |
| 8.1.1 | Personal names are entered by surname; up to three authors are all given; for four or more, all are recommended and first + `et al.` is permitted. Roles (organizer, editor, translator, etc.) may affect presentation. | Name-part handling, role mapping, locale terms, and truncation need separate tests. |
| 8.1.2 | Corporate authors use the recognized or document-displayed form. Government entities may require jurisdiction hierarchy. | Hayagriva must preserve literal/corporate names and CSL must not split them as personal names. |
| 8.1.3 | Event responsibility has its own entry behavior. | Event parent/container data need inspection. |
| 8.1.4 | Unknown authorship is entered by title; do not print “Author unknown”. | CSL must detect absent responsibility and make the title the leading element; capitalization must follow §§6.7 and 8.2.1. |
| 8.2 | Title and subtitle are separated by colon and transcribed as they appear. Under §8.2.1, when a title begins with an article, the article and the following word are written in uppercase; untitled works have specific descriptive-title rules. | Hayagriva 0.10.1 drops BibLaTeX `subtitle` and `titleaddon`. In addition, CSL 1.0.2 has no `text-case` operation that uppercases exactly the first two words; see technical limitations. |
| 8.3 | Edition is transcribed as it appears, with prescribed abbreviation conventions. | Preserve edition text; do not fabricate an edition. |
| 8.4 | Place of publication is transcribed; uncertain/unknown cases follow the standard's bracket and `[S. l.]` rules. | Missing-place substitution must be conditional on the relevant model and publication-data structure. |
| 8.5 | Publisher is transcribed; unidentifiable publisher uses `[s. n.]`; when both place and publisher are unidentifiable use `[S. l.: s. n.]`. | Do not print both substitutes independently if the prescribed combined form applies. |
| 8.6 | Dates may be publication, manufacture, distribution, performance, transmission, recording, access, etc.; uncertain/unknown dates have bracketed forms. Month/day/hour formats are prescribed. | `issued` may represent only a subset of these dates; distinguish publication date from filing/grant/defense/event/access dates. |
| 8.7–8.10 | Physical description, illustrations, dimensions, series/collections. | Some data are not represented by standard CSL variables or may require structured `note`/genre data. |
| 8.11 | Notes can describe original title and other identification details. | Do not use `note` as a catch-all for data that has a dedicated variable. |
| 8.12 | Academic-work details have their own order and punctuation. | Generic `Thesis` mapping does not guarantee all required course, degree, institution, deposit, and defense fields survive. |
| 8.13 | Availability/access details are transcribed according to the model and medium. | URL/access-date formatting and electronic description require specific tests. |

### Missing required values and substitutes

The formatter must not synthesize factual data. It may only emit a normative
placeholder where the standard explicitly defines one. Examples include:

- `[S. l.]` when the place cannot be identified under §8.4.4. Its use is
  model-specific; absence of a place in the source data is not, by itself,
  proof that the field is applicable to every document type.
- `[s. n.]` for an unidentified publisher.
- `[S. l.: s. n.]` when both place and publisher are unidentified, per §8.5.6.
- `[Sem título]` for an untitled work of art under §7.15.
- A descriptive designation assigned in square brackets for an untitled
  three-dimensional document under §7.19. This is not the same instruction as
  the literal `[Sem título]` used for a work of art.
- A bracketed year under §8.6.1.3 when no publication, distribution,
  copyright, printing, or other usable year can be found. The bracket content
  depends on documentary evidence (certain, probable, approximate, decade,
  century, or a bounded interval). An empty/missing `issued` value does not tell
  CSL which of those forms is justified; the user must encode the evidenced
  form in a field the pipeline preserves, or the formatter must omit it and
  document the limitation.

These are not global fallbacks. Their applicability depends on the document
model and the semantic state of the Hayagriva entry. Where no normative
substitute is prescribed or the processor cannot establish the required
condition, omit the missing value and prevent orphan punctuation. For the
place/publisher pair, the exact combinations in §§8.4.4–8.5.6 must be tested:
`[S. l.]`, `[s. n.]`, or the combined `[S. l.: s. n.]` form, as applicable. Record the
limitation if the required distinction is not representable.

## BibLaTeX → Hayagriva → CSL → Typst

The source bibliography is BibLaTeX, but Typst does not pass raw `.bib` fields
directly to CSL. The relevant stages are:

1. **BibLaTeX source** — the user-authored `.bib` file.
2. **Hayagriva BibLaTeX parser and interop conversion** — produces a typed
   Hayagriva entry model; fields may be normalized, moved to a parent entry,
   or discarded.
3. **CSL variable projection and citeproc formatting** — the processor sees
   the variables Hayagriva exposes, not the original BibLaTeX field names.
4. **Typst bibliography composition** — Typst applies the rendered CSL entries
   and the project-level paragraph/layout rules.

Typst 0.15.1 embeds Hayagriva 0.10.1. The relevant versioned implementation is
[Hayagriva `interop.rs` at v0.10.1](https://github.com/typst/hayagriva/blob/v0.10.1/src/interop.rs).
The Typst integration is in
[Typst `bibliography.rs` at v0.15.1](https://github.com/typst/typst/blob/v0.15.1/crates/typst-library/src/model/bibliography.rs).

### Entry-type conversion observed in Hayagriva 0.10.1

This table describes the conversion in `interop.rs`; the pipeline command must
be used to confirm the actual result for the project's installed CLI and the
actual source entries.

| BibLaTeX entry type | Hayagriva type / structure | Consequence for ABNT modeling |
| --- | --- | --- |
| `@book` | `Book` | Suitable base for a monograph, but does not by itself distinguish all monograph submodels. |
| `@article` | `Article` with a `Periodical` parent | Represents a periodical part; newspaper versus scholarly journal may need other evidence. |
| `@inbook` | `Chapter` with a `Book` parent | Supports part-of-monograph structure. |
| `@incollection` | `Anthos` with an `Anthology` parent | Supports a contribution in a collection. |
| `@inproceedings` | `Article` with a `Proceedings` parent; event metadata may create a `Conference` parent | Event proceedings share the `Article` type with journal articles. |
| `@proceedings` | `Proceedings` | Whole published proceedings. |
| `@collection` | `Anthology` | Collection-like whole. |
| `@periodical` | `Periodical` | Periodical collection. |
| `@thesis`, `@mastersthesis`, `@phdthesis` | `Thesis` | These BibLaTeX types converge; degree details need separate field support. |
| `@report`, `@techreport` | `Report` | The two BibLaTeX types converge. |
| `@patent` | `Patent` | Patent-specific model. |
| `@online` | `Web` | Web resource; does not automatically mean every ABNT electronic-only class. |
| `@manual` | `Reference` | Reference/manual model. |
| `@dataset` | `Repository` | Repository-like model. |
| `@software`, `@misc`, `@booklet`, `@set`, `@xdata`, and unrecognized BibLaTeX types | `Misc` | These types converge; unknown types fall through to `Misc`, so CSL cannot recover their original class from item type alone. |
| `@unpublished` | `Manuscript` | Manuscript model. |
| `@inreference` | `Entry` with a `Reference` parent | Entry within a reference work. |
| `@suppbook`, `@suppperiodical`, `@suppcollection` | `Misc` with `Book`, `Periodical`, or `Anthology` parent respectively | Supplement type itself is lost, although the parent relationship remains. |
| `@mvbook`, `@mvproceedings`, `@mvcollection`, `@mvreference` | `Book`, `Proceedings`, `Anthology`, `Reference` | Multi-volume whole types use the corresponding base Hayagriva type. |
| `@bookinbook` | `Book` with `Book` parent | Nested book relationship. |

### ABNT model to BibLaTeX/Hayagriva mapping matrix

This matrix identifies the best starting representation in the current
pipeline. It does **not** claim that a BibLaTeX type is an ABNT type. The
BibLaTeX type is only a transport choice; the CSL item type and parent
structure shown by Hayagriva determine which CSL branches are available.
Where multiple ABNT models collapse to one Hayagriva type, the current CSL
cannot reliably distinguish them using `type` alone. The actual YAML output
from the fixture or a real record is authoritative.

| ABNT model | BibLaTeX starting point | Hayagriva 0.10.1 result | CSL consequence / known gap |
| --- | --- | --- | --- |
| 7.1.1 monograph as a whole | `@book` | `Book` (possibly with volume/series parents) | Natural book branch. Subtitles and `titleaddon` are discarded upstream. |
| 7.1.2 academic work | `@thesis`, `@mastersthesis`, `@phdthesis` | `Thesis` | These classes converge. `type` becomes `genre`; master's/doctoral defaults exist for the two specialized thesis types. BibLaTeX `school` is not mapped by the current interop code; `institution` is mapped to organization. Course, degree and separate presentation/defense dates are not guaranteed as distinct CSL variables. |
| 7.2 electronic monograph | `@book` or `@thesis` with supported URL data; `@online` only when the source is actually a web resource | `Book`, `Thesis`, or `Web` | The electronic support/medium is not inferred from URL alone. Use a field that survives conversion only when it represents the actual medium. |
| 7.3 part of monograph | `@inbook` for a self-contained titled part; `@incollection` for a contribution in a collection | `Chapter` with `Book` parent; `Anthos` with `Anthology` parent | `In:` should be composed from child + parent variables. The part author and `bookauthor` must remain distinct. |
| 7.4 electronic part of monograph | 7.3 types plus URL/DOI fields where applicable | Same child/parent types as 7.3 | Same container constraints plus electronic-access details. |
| 7.5–7.6 correspondence | No dedicated supported type; `@letter` is unrecognized and becomes `Misc` | `Misc` | CSL cannot distinguish correspondence from other unknown types by item type. Recipient and physical description may not survive as structured values. |
| 7.7.1–7.7.4 periodical as a whole, collection, or issue | `@periodical`; `@collection` only for a collection rather than a serial | `Periodical` or `Anthology` | Whole-serial data differ from individual-article data. Validate volume, issue, publication span and consulted period in YAML. |
| 7.7.5–7.7.8 article/matter in periodical or newspaper | `@article` | `Article` with `Periodical` parent | Journal and newspaper articles converge. Distinguishing them needs reliable source data and possibly a dedicated convention; `type` alone does not restore a newspaper-specific CSL type. |
| 7.8.1–7.8.3 published event proceedings | `@proceedings` | `Proceedings`; event fields can add a `Conference` parent | Event name/date/venue may be parent data, while publication title and publication data remain on proceedings. |
| 7.8.4.1 contribution in published proceedings | `@inproceedings` | `Article` with `Proceedings` parent; event fields can add `Conference` parent | Shares `Article` with journal articles. CSL must use parent data rather than assume a flat event field. |
| 7.8.4.2 contribution in periodical related to event | `@article` | `Article` with `Periodical` parent | Event identification often needs to be carried in a supported note or other preserved field; confirm the exact model's order. |
| 7.8.5 electronic event contribution | `@inproceedings` or `@article` plus URL/DOI | Same as 7.8.4.1 or 7.8.4.2 | Electronic access is conditional on a valid URL and parsed access date. |
| 7.9–7.10 patent | `@patent` | `Patent` | Patent number is represented as a serial number; filing/grant dates are not necessarily separate from the main `date`. |
| 7.11.1–7.11.6 legal documents | Types such as `@legislation`, `@jurisdiction`, and `@legal` are not recognized; `@misc` is the available generic fallback | `Misc` | Major limitation: legislation, court decisions and normative acts cannot be selected as distinct CSL item types. Jurisdiction, epigraph, ementa, process and judgment data need structured field support that this conversion may not provide. |
| 7.12 civil/registry documents | No dedicated supported BibLaTeX type; generic `@misc` | `Misc` | Registry-specific type, book/folio and registration-date semantics are not modeled as a distinct item type. |
| 7.13.1–7.13.5 audiovisual and sound documents | `@video`, `@audio`, `@movie`, `@music` are unrecognized by this interop version; generic `@misc` is also available | `Misc` | Some role fields may survive as affiliated persons (e.g. director/producer), but the source type collapses to `Misc`; CSL cannot infer the proper audiovisual subtype. |
| 7.14 scores/partituras | No dedicated supported score type; generic `@misc` | `Misc` | Composer/instrument/publisher data may be carried as people and publication fields, but the score-specific model is not represented by item type. |
| 7.15–7.16 iconographic documents | `@artwork` and `@image` are unrecognized; generic `@misc` | `Misc` | Artwork/image classification and the untitled-work rule cannot be selected from item type alone. |
| 7.17–7.18 cartographic documents | No dedicated supported cartographic type; generic `@misc` | `Misc` | Scale, projection, datum, coordinates and sheet data do not have a complete structured mapping in this path. |
| 7.19 three-dimensional documents | No dedicated supported type; generic `@misc` | `Misc` | Three-dimensional object type and physical specification are not modeled distinctly; the assigned bracketed designation cannot be inferred. |
| 7.20 exclusively electronic-access items | `@online`, `@software`, or `@dataset` according to the actual resource | `Web`, `Misc`, or `Repository` | Software and dataset have distinct source mappings but become different Hayagriva types only for `@dataset`; `@software` collapses to `Misc`. E-mail follows the correspondence model, not generic web-resource logic. |

**Important fallback behavior:** Hayagriva 0.10.1 maps unrecognized BibLaTeX
entry types through `EntryType::Unknown(_) => Misc`. Examples include
`@letter`, `@legislation`, `@jurisdiction`, `@legal`, `@video`, `@audio`,
`@artwork`, `@image`, `@movie`, and `@music`. Their original entry-type name is
not preserved as the CSL item type. The `type` field may still become `genre`,
but CSL can test whether `genre` exists, not reliably recover the original
source entry-type token from that value. The pipeline's source inventory
therefore records source type alongside the Hayagriva YAML type.

### Field conversion watchlist

The following mappings and transformations are visible in Hayagriva 0.10.1's
BibLaTeX interop implementation. They are not a promise that each value is
available to every CSL branch; inspect `hayagriva.yaml` and the Typst preview.

| BibLaTeX field | Hayagriva conversion behavior | Implementation/test note |
| --- | --- | --- |
| `author` | Author person/organization list | Verify corporate names remain literal and name parts are suitable for ABNT ordering. |
| `editor` + `editortype` | Editor persons with role information | Role labels and role-specific display need tests. |
| `translator` | Affiliated person with translator role | May not be exposed in the same place as `author`/`editor`. |
| `bookauthor` | Author of the parent/container | Use container-author data for the whole work, not as the part author. |
| `title` | Entry title | Primary title variable. |
| `shorttitle` | Short-title value | Not a subtitle; must not be substituted for a missing subtitle. |
| `school` | Not mapped by Hayagriva 0.10.1 BibLaTeX interop | Academic-work institution/school data in `school` will not reach CSL. `institution` is mapped to organization; do not rename fields blindly when their semantics differ. |
| `subtitle`, `titleaddon` | Explicitly ignored by current interop conversion | Known data-loss limitation; ABNT subtitle formatting cannot be implemented from these fields without upstream changes or a supported alternate representation. |
| `maintitle`, `booktitle`, `journaltitle` | Used to build parent/container titles | Can become CSL container variables rather than child-entry title data. |
| `eventtitle`, `eventdate`, `venue` | Can build a conference parent for proceedings-related entries | Event metadata must be checked in YAML; it is not necessarily a flat field on the child. |
| `date` | Parsed into a typed date | Prefer ISO-like BibLaTeX date values and inspect partial dates. |
| `year`, `month` | Legacy date parts are not equivalent to a typed `date` in this conversion | Prefer `date`; do not expect `month` alone to yield a CSL `issued` date. |
| `edition` | Edition value, sometimes moved to a parent for nested/series structures | Test on the actual entry class. |
| `volume` | Volume value; may be associated with parent/container | Distinguish work volume, journal volume, and tome in the ABNT model. |
| `number` | Converted according to item type, e.g. issue or serial number | Do not assume BibLaTeX `number` always becomes CSL `number` or `issue`. |
| `pages` | Page range | Use BibLaTeX `pages`; singular `page` is not the mapped source field. |
| `pagetotal` | Page total only when parsed as an integer | Textual physical descriptions may not survive as numeric page total. |
| `publisher`, `location` | Combined publication information, with publisher and place components | Test missing place/publisher and normative substitutes. |
| `organization`, `institution` | Both can represent organization; `organization` takes precedence when both are set | Avoid populating both unless precedence is intended. |
| `doi`, `isbn`, `issn` | DOI/ISBN/ISSN identifiers | Check CSL variable capitalization (`DOI`, `ISBN`, `ISSN`). |
| `url`, `urldate` | URL parsed only when valid; access date parsed as a typed date and tied to a valid URL | Use a valid URL and a typed `urldate`; inspect `URL` and `accessed`. |
| `type` | Genre | Potentially useful for thesis/report/document descriptors, but exact display is model-specific. |
| `note`, `annotation`, `addendum`, `howpublished` | `note` is retained; annotation/addendum are fallbacks when note is absent; `howpublished` is stored as a note (on the parent for container entries). | Use only for genuinely additional notes, not to mask unavailable structured fields. |
| `chapter` | Chapter number | Distinct from page range and the CSL item type. |
| `series` | May create a series/parent relationship | Check the YAML parent structure before selecting collection variables. |
| `version` | Stored as a keyed serial number (`version`). | Confirm the CSL projection exposes it before using it in the reference. |
| `holder` | Stored as an affiliated person with holder role. | Check role variables and do not assume it is a publisher. |
| `date` intervals | Hayagriva's current `Between(start, end)` conversion stores the end date only; before/after distinctions are also reduced. | The original interval/bound semantics cannot be reconstructed by CSL. The audit warns about slash-delimited date ranges. |

### CSL variable targets to verify

The following standard CSL variables are candidate destinations for the
corresponding Hayagriva data. Actual availability must be confirmed from the
converted YAML and the pipeline's Typst preview rather than inferred from the
BibLaTeX field name.

| Data role | CSL variable(s) to investigate |
| --- | --- |
| Main responsibility | `author`, `editor`, `translator`, `container-author` |
| Titles | `title`, `title-short`, `container-title` |
| Publication | `publisher`, `publisher-place`, `issued`, `edition` |
| Container/serial data | `volume`, `issue`, `number`, `collection-title` |
| Pagination/extent | `page`, `number-of-pages`, `chapter-number` |
| Electronic identifiers | `DOI`, `ISBN`, `ISSN`, `URL`, `accessed` |
| Document characterization | `genre`, `note` |

Use CSL `group` elements for optional sequences and delimiters so empty values
remove their separators. Prefer one group delimiter over punctuation embedded
independently in each variable's prefix/suffix. Check both cases where a middle
field is absent and where every field in a group is absent.

## Known technical limits to document rather than conceal

1. **Subtitles and title addenda:** Hayagriva 0.10.1's BibLaTeX interop code
   contains an explicit note that `subtitle` and `titleaddon` are ignored.
   CSL cannot format data it never receives.
2. **Converged item types:** distinct BibLaTeX entry types can become one
   Hayagriva type (`@software`, `@misc`, and `@booklet` become `Misc`; several
   thesis/report types also converge). If the original type is not preserved
   elsewhere, a CSL conditional cannot distinguish those models.
3. **Parent/container conversion:** chapter, article, and event data can be
   moved to a parent entry. A CSL rule looking only at child variables will
   miss that information.
4. **Unrecognized BibLaTeX types:** non-standard types such as `@letter`,
   `@legislation`, `@jurisdiction`, `@video`, `@audio`, `@artwork`, and
   `@image` fall through to `Misc` in Hayagriva 0.10.1. The original type token
   is not preserved as the CSL item type. The Python source inventory and its
   watchpoints retain the declared type for diagnosis, but the CSL itself does
   not receive that inventory.
5. **Fields without first-class model support:** some ABNT models require
   highly specific data (e.g. legal-document jurisdiction/epigraph/ementa,
   filing and grant dates, recipient, track locator, cartographic scale,
   dimensions, physical-medium description, or academic program/degree). A
   generic `note` or `genre` may preserve text but does not automatically
   make it semantically addressable to CSL.
6. **Distinct dates and intervals:** publication, defense, event, filing, grant,
   registration, recording, and access dates are not interchangeable. If
   Hayagriva exposes only one date in the relevant structure, CSL cannot infer
   the others. In addition, `DateValue::Between(start, end)` currently converts
   to the end date only, and before/after qualifiers are reduced; these details
   cannot be reconstructed in CSL.
7. **Physical description:** a numeric page total is not a general-purpose
   substitute for `1 mapa`, `1 fotografia`, `1 CD`, file format, dimensions,
   scale, duration, or other physical descriptions.
8. **Corporate author/name-part handling:** the parser's person model and CSL
   name formatting may not preserve every cataloging edge case; test
   corporate authors, government hierarchies, particles, family suffixes, and
   roles separately.
9. **Punctuation/conditional substitutes:** CSL can conditionally print
   available variables, but it cannot safely infer facts that Hayagriva has
   discarded or distinctions that its model has collapsed.
10. **Initial-article capitalization (§8.2.1):** when the title starts with an
    article, the standard requires the article and the following word in
    uppercase. CSL 1.0.2 `text-case` offers `capitalize-first` (only the first
    character of the first word), `capitalize-all` (initials of all words), and
    `uppercase` (the entire string), but no operation for exactly the first two
    words. Plain CSL therefore cannot implement this transformation exactly.
    Do not uppercase the whole title as a substitute; document the residual
    limitation unless the project later adds a preprocessing stage.
11. **Academic institution field (`school`):** Hayagriva 0.10.1's BibLaTeX
    interop reads `institution` into its organization structure but does not
    map `school`. A thesis entry that supplies only `school` loses that data
    before CSL. The diagnostic pipeline warns about this; do not silently
    reinterpret another field as the school.

Whenever a requirement cannot be implemented with the available Hayagriva
model/CSL interface, document the exact clause, the missing distinction or
field, the relevant upstream conversion behavior, and the visible consequence.
Do not silently replace it with unrelated metadata.

## Diagnostic workflow

`scripts/haya.py` is a diagnostic tool, not a full BibLaTeX parser or an ABNT
validator. Its `pipeline` command creates a reproducible trace without
compiling the user's complete template:

```bash
python3 scripts/haya.py pipeline tests/fixtures/bibliography/hayagriva_mapping.bib
```

The mapping fixture is synthetic and deliberately probes parent/container
relationships, dates, identifiers, URLs, and fields known to be dropped or
normalized. It is not an ABNT reference example. For a check against an
existing project bibliography, use `tests/fixtures/references.bib` as the
input instead.

By default, artifacts are written under `.build/haya/<bibliography-stem>/`.
The input bibliography, CSL, and output directory must be inside the repository
root because the pipeline also creates a minimal Typst integration probe under
Typst's `--root` sandbox.

The pipeline creates:

| Artifact | Meaning |
| --- | --- |
| `source-inventory.json` | Heuristic inventory of entry keys, declared BibLaTeX types, field names, and raw field expressions. It does not expand macros or crossrefs. |
| `hayagriva.yaml` | Actual output of the Hayagriva CLI's BibLaTeX conversion. This is the primary intermediate conversion artifact. |
| `hayagriva-reference.txt` | Built-in Hayagriva APA rendering for parser sanity checking only; it does not use Quati's CSL. |
| `hayagriva-project-csl.json` | Direct Hayagriva Rust API rendering with the project CSL. Contains each bibliography key, plain text, HTML, optional first field, output order, and layout metadata. |
| `hayagriva-project-csl.txt` | Readable direct CSL output with explicit keys and the order returned by the CSL processor. |
| `hayagriva-project-csl.html` | Sanitized browser-readable direct CSL output; keeps safe formatting tags/styles and absolute HTTP(S) links. |
| `typst-preview.typ` | Generated minimal Typst probe that cites every entry and applies the selected project CSL. |
| `typst-preview.pdf` | Small diagnostic rendering through the Typst version installed locally. It is not the final Quati document. |
| `typst-preview.txt` | Text extracted from the diagnostic PDF if `pdftotext` is installed. |
| `run.json` | Exact commands, tool versions, input/CSL checksums, stage statuses, and watchpoints. |
| `report.md` | Human-readable summary and interpretation guidance. |

### Direct CSL runner

The direct renderer is a small Rust binary in
`scripts/haya-csl-runner/`, pinned to Hayagriva `=0.10.1`. It calls the same
public APIs used by the library's documented workflow:

1. Parse BibLaTeX with `hayagriva::io::from_biblatex_str`.
2. Load the project CSL with `IndependentStyle::from_xml`.
3. Load Hayagriva's embedded CSL locale archive (`archive::locales()`).
4. Register every entry as a citation request and finish a bibliography
   request using the CSL's default locale.
5. Serialize every rendered bibliography item in both plain-text and HTML
   formats, retaining its original BibLaTeX key and the CSL-produced order.

The runner requires Cargo and Rust `1.85.0` or newer (Rust edition 2024). On
first execution Cargo may download and compile the pinned dependencies. Its
build cache is directed to `.build/haya-csl-runner-target/`, which is ignored
by Git. The helper emits JSON on stdout and build/parser diagnostics on stderr;
`haya.py` validates the JSON contract before creating the `.txt` and `.html`
views. The JSON includes Hayagriva's raw HTML serialization for diagnostics;
it is data, not a file to open as a web page. The standalone `.html` view is
sanitized by an allowlist: it keeps basic formatting tags, a small set of safe
inline CSS values, and absolute HTTP(S) links, while removing active content,
arbitrary attributes, and unsafe link schemes. The JSON also includes the CSL
`hanging-indent`, `line-spacing`, `entry-spacing`, and `second-field-align`
metadata so these values can be compared with the Typst integration behavior.
Hayagriva documents `Markup` output nodes as content that should be processed
by Typst; if a style emits such nodes, treat the direct serialization as a
diagnostic representation and use the Typst preview as the integration
reference.

This stage isolates BibLaTeX parsing, Hayagriva's internal data model, and
custom CSL processing from PDF composition. It is the preferred fast feedback
loop when editing the CSL, but it does **not** test Typst paragraph spacing,
fonts, page breaks, or profile-specific layout.

### Typst integration preview

The separate Typst preview verifies that the project's actual compiler path
can load the same CSL and bibliography. The project pins Typst `0.15.1`, which
embeds Hayagriva `0.10.1`. The CLI conversion, direct Rust runner, and Typst
preview are separate executions; compare all three versions in `run.json`.
A Hayagriva CLI mismatch must be treated as a possible source of conversion
differences. The direct runner always uses the pinned Hayagriva crate; Typst
uses the Hayagriva version embedded in the installed Typst compiler.

The bibliography acceptance check is one end-to-end Typst compilation. It
uses the BibLaTeX fixture consumed by the bibliography document and produces
the PDF with Quati's actual CSL and bibliography layout:

```bash
python3 scripts/test.py --only bibliography
```

The output is `.build/smoke/reference_rules.pdf`. Compare its references with
the corresponding examples in NBR 6023:2025. Successful compilation confirms
that the real BibLaTeX → Hayagriva → CSL → Typst path completes; it does not,
by itself, establish that the output matches the standard. The `haya.py`
`csl`, `audit`, `inspect`, and `pipeline` commands remain optional diagnostics
for investigating a field that disappears or changes during conversion; they
are not additional acceptance tests.

The pipeline invokes the CLI reference command with the explicit built-in
`apa` style (`reference --style apa`), because Hayagriva 0.10.1 requires the
`--style` argument. `hayagriva-reference.txt` is only a parser sanity check;
it is not evidence that the project's custom CSL was applied. The direct Rust
runner and Typst preview both use the project CSL, but only the latter tests
the Typst integration and page composition. None of these tests establishes
normative correctness: each output must still be compared to the relevant
NBR 6023:2025 model and examples.

The standalone `csl` command is the fast iteration loop: it writes the same
keyed JSON, text, and sanitized HTML artifacts without running the CLI sanity
check or compiling a Typst preview. The direct CSL stage inside `pipeline` is
marked `skipped` when Cargo is unavailable; the other stages continue
independently when possible. The Typst preview is likewise optional when Typst
is unavailable. A failed stage returns a non-zero pipeline status and leaves
its stdout/stderr artifacts and details in `report.md` and `run.json`.

## Implemented first tranche

`tests/examples/bibliography/reference_rules.typ` consumes
`tests/fixtures/bibliography/reference_rules.bib` directly. The records are
synthetic and identify the models they exercise; they are not transcriptions of
the examples printed in the standard. The fixture is compiled through the
end-to-end Typst/CSL path; the direct Rust renderer is an optional diagnostic
aid.

| Model | Status | Implemented behavior / known limit |
| --- | --- | --- |
| 7.1.1 — Book/folheto | Initial support | Author or title-led entry; title emphasis; edition; translator in direct name order; place/publisher/date; volume; page total; dimensions; collection; original title; note; ISBN/DOI; URL/access date. Missing place and publisher use `[S. l.]` and `[s. n.]` respectively; when both are missing, use the combined `[S. l.: s. n.]` form (8.4.4–8.5.6). Electronic-support descriptors are italicized. |
| 7.1.2 — Academic work | Partial support | Author/title/year/genre/organization/place/page total and online access. The place placeholder `[S. l.]` is used when the thesis has no place. The Hayagriva mapping exposes only one `issued` date, so Quati cannot separately print deposit year and defense/presentation date; `school` is dropped, while `institution` is mapped to organization. |
| 7.2.1 — Electronic/physical monograph | Partial support | Uses the book model and emits the available support description from `genre` in italics (e.g. `E-book`). The CSL projection does not currently expose a typed `medium` variable for other support descriptions. |
| 7.2.2 — Online monograph | Initial support | Uses the book model and appends `Disponível em:` and `Acesso em:` when URL/accessed are available. |
| 7.3 — Part of monograph | Partial support | Part author/title, part translator when supplied, `In:`, container author and editor/organizer when both are supplied, highlighted container title, volume, date, chapter/page locator, ISBN/DOI and online access. Parent publisher/place/edition are not exposed as child CSL variables by Hayagriva 0.10.1; no false `[S. l.]`/`[s. n.]` is emitted for those inaccessible parent values. |
| 7.4 — Electronic part of monograph | Partial support | Same part model plus DOI, URL/access date, and an italicized support description when BibLaTeX `type` is supplied. Hayagriva does not expose a typed `medium` variable; parent publication data remain unavailable to the child CSL item. |
| 7.7.5 — Journal article | Partial support | Part author/title, translator when supplied, highlighted periodical title, place, volume, issue when available, pages and full publication date. In the current Hayagriva 0.10.1 conversion, BibLaTeX `number` is available to the article CSL item as `issue`, and `location` is available as `publisher-place`; both are rendered (covered by the print and electronic article fixtures). ISSN remains on the article item when supplied. |
| 7.7.6 — Electronic journal article | Partial support | 7.7.5 plus DOI, URL/access date, and an italicized support description when `type` is supplied and retained on the article item. |
| 7.20 — Exclusive electronic-access document | Initial support | Webpage/online entries use author/title, edition, place, date, genre/note and online access. The model is limited to the variables Hayagriva exposes; platform/service data in `howpublished` arrives as a generic note. |

Elements complementary to the individual entry are emitted whenever the
user supplies them, the document model permits them, and Hayagriva exposes
them to CSL. The formatter does not enforce a collection-wide selection of
complementary elements under §6.8. When a CSL variable cannot distinguish a
genuinely missing field from a field moved to an inaccessible Hayagriva parent,
the formatter omits the value rather than inserting a normative placeholder
that might be false.

The current fixture exercises a fully populated book, four authors, a
title-led work, volume, missing publication data, an online book, edited,
organized, and author-container parts, an online part, print/electronic journal
articles, a thesis with and without a place, and an exclusive online-access
resource. These entries are synthetic, not copied from the ABNT examples, so
they demonstrate the compilation path but do not establish subsection-level
normative conformity. The normative fixture should use the examples in the
standard as the source for each corresponding BibLaTeX record.

### First-tranche technical limitations

- `subtitle` and `titleaddon` are discarded by Hayagriva 0.10.1's BibLaTeX
  parser. Titles in this fixture therefore contain no expectation that a
  subtitle will be recovered from those fields.
- For translations, the NBR examples show translator names in direct order
  after `Tradução:`; the style deliberately does not invert or uppercase those
  names as it does for the entry's main author.
- CSL 1.0.2 cannot uppercase exactly the first two words of a title-led entry.
  The no-author fixture stores the normative initial casing (`O GUIA ...`) in
  its `title`; the formatter preserves the string and does not uppercase the
  entire title.
- For nested chapters/articles, Hayagriva stores some publication data on
  parent entries. For `@incollection` and `@inbook`, `edition`, `number`,
  `publisher`, and `location` are assigned to the parent; the child CSL item
  has no equivalent projection for parent `publisher`, `publisher-place`, or
  `edition`. For `@article`, the BibLaTeX `number` field is exposed on the
  article item as CSL `issue`, and `location` is exposed as
  `publisher-place`; both are rendered by this style. The output can
  therefore remain incomplete for parent publication fields on nested
  chapters. Because the CSL cannot distinguish an absent value from a field
  stored only on an inaccessible parent, the formatter does not emit a
  possibly false `[S. l.]` or `[s. n.]` for nested parts.
- A thesis has distinct normative deposit and presentation/defense dates.
  BibLaTeX `@thesis` currently yields one date variable in this conversion, so
  the CSL prints it once and does not infer a second date. The thesis place
  placeholder is applied when `publisher-place` is empty, because place is an
  essential element for this model.
- `pagetotal` becomes a numeric CSL `number-of-pages`; the conversion does not
  preserve whether the source describes pages (`p.`) or leaves (`f.`). The
  first tranche uses `p.` for the numeric extent and documents this as a
  limitation rather than guessing the physical pagination unit for academic
  works whose examples may use `f.`.
- `@online` is represented as Hayagriva `Web` and can match CSL `webpage`.
  This does not mean every service-specific field in the NBR 7.20 examples is
  structurally modeled; `howpublished` is a generic note, not a typed platform.
- The bibliography fallback for types outside this tranche is intentionally
  minimal (author/title only). It is not a claim that those document classes
  have a conforming ABNT reference model. Events, legal materials, patents,
  correspondence, audiovisual, iconographic, cartographic, and other models
  still require their own mappings and CSL branches.

Compile the bibliography fixture through the complete Quati path with:

```bash
python3 scripts/test.py --only bibliography
```

This produces `.build/smoke/reference_rules.pdf`. The PDF is the artifact to
compare against the relevant normative examples; the direct CSL output and
intermediate Hayagriva files are only needed when diagnosing a discrepancy.

## References

- ABNT. **ABNT NBR 6023:2025 — Informação e documentação — Referências —
  Elaboração**. 3. ed. 21 May 2025. See especially §§4, 6–9 and Annexes A–B.
  [Reference PDF](https://bkpsitecpsnew.blob.core.windows.net/uploadsitecps/sites/149/2025/05/Referencias-NBR-6023-2025.pdf).
- Hayagriva 0.10.1 API documentation (custom CSL styles and `from_biblatex_str`):
  <https://docs.rs/hayagriva/0.10.1/hayagriva/>.
- `biblatex` 0.12.0 parser dependency used by Hayagriva 0.10.1:
  <https://docs.rs/biblatex/0.12.0/biblatex/>.
- Hayagriva 0.10.1, BibLaTeX interoperability implementation:
  <https://github.com/typst/hayagriva/blob/v0.10.1/src/interop.rs>.
- Typst 0.15.1, bibliography integration:
  <https://github.com/typst/typst/blob/v0.15.1/crates/typst-library/src/model/bibliography.rs>.
- Citation Style Language 1.0.2 specification, `text-case` transformations:
  <https://docs.citationstyles.org/en/stable/specification.html#text-case>.

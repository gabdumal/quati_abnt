# Supplementary material examples. Exemplos de material suplementar

These examples exercise the standalone `quati-abnt.supplementary_material`
module in different surrounding text flows and profiles.

- `defaults.typ` uses the module's default lettered appendix and annex labels.
  Each category has its own sequence, so both begin with A.
- `slides_24pt.typ` uses a 24 pt text flow and demonstrates the unlettered form
  available for a single appendix or annex under NBR 6029:2023 §§4.2.3.4–5.
- `academic_work.typ` uses the academic-work profile. Its heading rules control
  typography, alignment, spacing, and page starts; the module only supplies the
  semantic heading text and label.
- `article.typ` uses the article profile and the same semantic module API.

The module does not set font family, font size, capitalization, alignment,
leading, paragraph spacing, page breaks, or page numbering. It emits a level-one
heading with the designation, optional uppercase letter, dash, and title. The
active document profile formats that heading.

Use `lettered: false` only when there is exactly one appendix or annex in the
corresponding sequence and the target standard permits the unlettered form,
for example NBR 6029:2023 §§4.2.3.4–5. The default is `true`, as required by
NBR 14724:2024, NBR 15287:2025, and NBR 6022:2018.

NBR 10719:2025 is listed as a current standard by the project, but its full
appendix/annex clauses were not available for this review. The module does not
claim verified conformity with that edition yet.

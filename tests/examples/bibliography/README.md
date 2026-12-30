# Bibliography examples

These Typst files demonstrate author–date citations, narrative citations,
reference lists, and link integration. Portuguese fixtures set `lang: "pt"` and
`region: "BR"`. The `.bib` files are in `tests/fixtures/bibliography/`.

Compile a fixture from the repository root with the package-path setup used by
`scripts/test.py`. The artifact suite compiles `citation_rules.typ` to verify that
independent use of the bibliography module inherits Typst's default spacing;
profile-specific reference spacing is checked in the article and academic-work
artifacts.

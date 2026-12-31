# Bibliography examples

These Typst files demonstrate author–date citations, narrative citations,
reference lists, and link integration. Portuguese fixtures set `lang: "pt"` and
`region: "BR"`. The `.bib` files are in `tests/fixtures/bibliography/`.

Compile a fixture from the repository root with the package-path setup used by
`scripts/test.py`. The artifact suite compiles `citation_rules.typ` to verify that
independent use of the bibliography module inherits Typst's default spacing and
`element_title.typ` to verify that a custom title is emitted as a separate native
heading. Profile-specific reference spacing is exercised in the article and
academic-work artifacts. Typst 0.15.1 does not expose the first bibliography
entry to show rules, so the title-to-first-entry gap remains a documented
limitation pending a public entry-level API.

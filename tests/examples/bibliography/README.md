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


`reference_rules.typ` compiles the BibLaTeX fixture
`tests/fixtures/bibliography/reference_rules.bib` through Quati's canonical
CSL and Typst bibliography layout. Run `python3 scripts/test.py --only
bibliography` from the repository root to produce
`.build/smoke/reference_rules.pdf`. This is the single end-to-end bibliography
compilation used for review. The current entries are synthetic rather than
transcriptions of the standard's examples, so the PDF is not yet evidence of
subsection-level normative conformity; that requires replacing/expanding the
fixture with the corresponding examples from NBR 6023:2025.

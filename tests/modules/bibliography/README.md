# Bibliography module examples

These standalone Typst documents are for manual compilation and visual
inspection; `scripts/test.py` does not register them as PDF artifacts. They set
`#set text(lang: "pt", region: "BR")` so Hayagriva uses the Portuguese CSL
locale, including the conjunction *e*.

| File | Behavior to inspect |
| --- | --- |
| `defaults.typ` | Default `Referências` heading, parenthetical citation, and narrative citation. |
| `element_title.typ` | Custom reference-list heading. |
| `links_compatibility.typ` | Link colors and citation hyperlinks with bibliography configuration. |
| `citation_author_rules.typ` | Author abbreviation and name disambiguation. Same-surname/same-year references are affected by the known Hayagriva 0.10.1 defect and are not conformance examples. |
| `citation_rules.typ` | NBR 10520:2023 §6.1 author–date cases: personal and corporate authors, government institutions, title-led citations for authorless sources, locators, four-or-more-author *et al.*, parenthetical and narrative forms, surname disambiguation, year suffixes, and grouped citations. |

The corresponding BibLaTeX fixtures are in `tests/fixtures/bibliography/`.
For an authorless narrative citation, the example supplies
`authorless_title: [Inglês]` because Hayagriva 0.10.1 suppresses the CSL title
substitute in `form: "prose"`. The helper inserts the title before the
parenthetical date and locator. NBR 10520:2023 §6.1.1.4 explicitly illustrates
the parenthetical title-led form; the narrative form is a package integration.
Missing bibliographic metadata is not invented when the standard provides
only a citation call. Synthetic Reeside and Brasil titles are identified in
the `.bib` comments and make `a`/`b` suffix ordering deterministic.

Use `scripts/haya.py inspect`, `scripts/haya.py audit`, and
`scripts/haya.py render` to inspect Hayagriva without compiling a PDF; see
[`scripts/README.md`](../../../scripts/README.md).

## Compile the citation matrix manually

From the repository root:

```bash
mkdir -p .build/package-path/preview/quati-abnt/0.3.0
cp -a src template typst.toml README.md LICENSE thumbnail.png \
  .build/package-path/preview/quati-abnt/0.3.0/
typst compile --root . --package-path .build/package-path \
  --creation-timestamp 0 tests/modules/bibliography/citation_rules.typ \
  .build/citation_rules.pdf
```

This compiles the source from the working tree, not a cached package copy. The
fixture's `.bib` file is resolved relative to its Typst document.

## BibLaTeX keys and reference emphasis

Use descriptive keys in the form
`first_author_or_title:year:descriptive_words`, for example
`brasil:1995:plano_diretor_reforma`. Use a normalized organization name for a
corporate author and a distinctive title word for a work without an identified
author. Typst accepts colons and Unicode in native labels:

```typst
#cite(<brasil:1995:plano_diretor_reforma>)
#cite_prose(<brasil:1995:plano_diretor_reforma>)
```

The project selects **bold** for reference-title emphasis. NBR 6023:2025 §6.7
also permits italics or underlining, provided the chosen treatment is uniform.
The CSL intends to retain every author in reference entries; Hayagriva 0.10.1
may violate this in the same-surname/same-year case described above.

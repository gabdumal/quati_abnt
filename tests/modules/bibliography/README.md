# Bibliography module examples

These standalone documents are the manual review examples for the bibliography
module. Compile them individually when checking Typst integration, citation
forms, reference-list title, and paragraph layout.

| File | Behavior to review |
| --- | --- |
| `defaults.typ` | Default `Referências` title, parenthetical citation, and prose citation. |
| `element_title.typ` | Custom reference-list title with the same citation and formatting behavior. |
| `links_compatibility.typ` | Composes `links.configure()` with bibliography configuration and checks hyperlink and citation colors. |
| `citation_author_rules.typ` | Manual example for three-author citations, four-author *et al.* citations, complete reference author lists, same-surname disambiguation, and same-author/same-year suffixes. Same-surname/same-year output is subject to the known Hayagriva 0.10.1 defect documented in `docs/modules/bibliography.md`; do not treat that portion as a passing compliance example. |

The corresponding BibLaTeX input is `tests/fixtures/bibliography/citation_author_rules.bib`.
Use `scripts/haya_inspect.sh`, `scripts/haya_audit.sh`, and `scripts/haya_render.sh`
to inspect Hayagriva's parser and renderer directly without compiling a PDF.

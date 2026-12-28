# Bibliography module examples

These standalone documents are the manual review examples for the bibliography
module. Compile them individually when checking the rendered citation forms,
reference-list title, and paragraph layout. They are also compiled and inspected
by `scripts/test.py` so the examples remain covered by the artifact suite.

The module API contract is maintained in
[`docs/modules/bibliography.md`](../../../docs/modules/bibliography.md).

| File | Behavior to review |
| --- | --- |
| `defaults.typ` | Default `Referências` title, parenthetical citation, and prose citation. |
| `element_title.typ` | Custom reference-list title with the same citation and formatting behavior. |
| `links_compatibility.typ` | Composes `links.configure()` with the bibliography configuration and checks hyperlink and citation colors. |

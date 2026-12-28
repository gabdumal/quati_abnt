# Links Module. Módulo de ligações

These documents produce standalone PDFs that exercise the public `links` API
independently of either document profile. The module exposes `configure` as its document transformation and
provides a `style` namespace for shared defaults. The default link color is defined in
`src/links/style.typ`.

| File | Rendered behavior inspected |
| --- | --- |
| `defaults.typ` | Links, citations, references, and footnotes use the default color from `src/links/style.typ` when no override is supplied. |
| `color.typ` | An explicit color overrides the style default for links, citations, references, and footnotes. The fixture uses Typst's predefined `red` (`#ff4136`). |
| `../footnotes/links_compatibility.typ` | The links and footnotes transformations compose, including generated footnote backlinks. |
| `../footnotes/slides_24pt.typ` | Both modules work together in a standalone 24 pt presentation. |

The generated PDFs are inspected for external link annotations and rendered link
colors. Invalid colors are exercised by `tests/fixtures/invalid_api/invalid_links_color.typ`;
the resulting compiler diagnostic is retained as a text artifact.

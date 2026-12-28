# Footnotes Module. Módulo de notas de rodapé

The `footnotes` module formats native Typst footnote entries independently of
both document profiles. It exposes only `configure`, which returns a document
transformation intended for direct use in a `show` rule.

| File | Rendered behavior inspected |
| --- | --- |
| `defaults.typ` | 12 pt and 10 pt page runs; PDF-level checks expect 11 pt and approximately 9.167 pt footnotes. |
| `links_compatibility.typ` | Footnote markers, generated backlinks, and links inside footnote bodies; PDF-level check expects 11 pt. |
| `slides_24pt.typ` | A standalone 16:9 presentation with 24 pt text, no ABNT template, and 22 pt footnotes in both slides. |

Footnote text uses `font_size_for_smaller_text` from the shared style module.
That value is expressed in `em`, so it is relative to the text size of the
containing Typst flow. Typst 0.15.1 applies an additional built-in `0.85em`
scale to `footnote.entry`; the module divides by `0.85` before applying the
shared factor, preventing the two reductions from compounding. Establish the
main text size at the beginning of each flow (or start a new page run with an
explicit page break). The artifact suite requires PyMuPDF and inspects the
embedded font sizes in the generated PDFs; it does not inspect implementation
source or assert Typst syntax.

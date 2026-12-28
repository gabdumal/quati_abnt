# Footnotes module. Módulo de notas de rodapé

The `footnotes` module formats native Typst footnote entries independently of
the `article` and `academic_work` profiles.

## Public API

The module exports only `configure`. Call it directly as a show rule:

```typst
#show: quati-abnt.footnotes.configure()
```

`configure` takes no parameters and returns a document transformation. It
sets the footnote-entry gap, clearance, separator, and indentation, and formats
the footnote marker and body. Footnote text uses `font_size_for_smaller_text`
from the shared style module. That value is expressed in `em`, so its absolute
size is derived from the text size of the containing Typst flow. The module does
not read the document's base font size through `state`, and it does not assume
a 12 pt document.

Typst lays out footnote entries using the styles of their containing content
flow. A locally scoped `set text(size: ...)` where `#footnote` is called may not
apply to the entry at the bottom of the page. For predictable results, establish
the text size at the beginning of the flow. Footnote-entry styles must also be
uniform within a page run, so use an explicit page break when the next run needs
a different base text size.

There is one additional detail in the pinned Typst 0.15.1 implementation:
`FootnoteEntry::show_set` applies `text(size: 0.85em)` before the custom entry
show rule. Consequently, setting `font_size_for_smaller_text` directly inside
that rule compounds the reduction: `0.85 × 0.916667 = 0.779167` of the main
text size. The module divides the shared factor by `0.85` to neutralize Typst's
built-in reduction before applying the intended factor once. This compensation
is deliberately tied to the compiler pinned in `tooling/toolchain.json`; revisit
it when upgrading Typst. See the [Typst 0.15.1 footnote implementation](https://github.com/typst/typst/blob/v0.15.1/crates/typst-library/src/model/footnote.rs#L1454-L1466), [footnote documentation](https://typst.app/docs/reference/model/footnote/), and [text-size documentation](https://typst.app/docs/reference/text/text).

## Standalone examples

The standalone examples in `tests/modules/footnotes/` are compiled independently
by `scripts/test.py`. They cover 12 pt and 10 pt page runs, integration with the
`links` module, and a 24 pt slide presentation without either ABNT profile. The
artifact runner requires PyMuPDF and inspects the embedded PDF text sizes: 11 pt,
approximately 9.167 pt, and 22 pt respectively. Source syntax and implementation
patterns are not asserted by the test suite; they are reviewed through the editor
and compiler during development.

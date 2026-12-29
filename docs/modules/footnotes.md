# Footnotes module

The `footnotes` module formats native Typst footnotes as explanatory notes.
It supports notes placed at the bottom of the page. It does not implement
reference notes (NBR 10520:2023 §8.1), notes in the page margins, or endnotes.
The package uses the author–date citation system; numeric citations are outside
its scope.

## Public API

The module exports only `configure`. Call it before document content:

```typst
#show: quati-abnt.footnotes.configure()
```

`configure()` takes no arguments and returns a document transformation. It
styles Typst's native `#footnote[...]` elements and leaves their numbering,
linking, line wrapping, and page splitting to Typst.

The formatter applies the following presentation to native footnote entries:

- Sequential Arabic numbering throughout the document, including across
  first-level and lower-level headings. Numbering is not restarted at headings
  or page boundaries.
- A superscript marker linked to its entry and a native return link.
- The native footnote-entry layout, which keeps continuation lines aligned and
  supports entries that continue across pages.
- A 0.5 em gap between consecutive entries, preventing adjacent note blocks
  from running together.
- A 5 cm separator and 1 em clearance between the document body and the
  footnote area.
- Smaller text and single line spacing, inherited proportionally from the
  surrounding text flow.

Restarting explanatory-note numbering at headings is explicitly unsupported.
The module exposes no option to enable it. NBR 10520:2023 §8.2 requires
sequential Arabic numbering and disallows restarting on each page. The package
uses continuous numbering through the document rather than introducing a
separate heading-based numbering policy.

The article profile may use asterisk markers for author curriculum annotations
in its opening. Those annotations form a separate prefatory sequence; the
article body starts its explanatory notes at 1. This is not a heading-based
restart feature.

The smaller font size uses `font_size_for_smaller_text` from the shared style
module. That value is expressed relative to the active text flow, so the
formatter does not assume a 12 pt document. Establish the text size before
page content; footnote-entry styles must be uniform within each page run. Use
an explicit page break before a new page run that needs a different base text
size.

The pinned Typst 0.15.1 implementation applies `text(size: 0.85em)` to each
footnote entry. The module compensates for this built-in scale before applying
the shared `0.916667em` smaller-text factor. It relies on the native entry
renderer instead of recreating the marker/body layout with custom blocks or a
grid. Revisit the compiler-specific compensation when upgrading Typst. See the
[Typst 0.15.1 footnote implementation](https://github.com/typst/typst/blob/v0.15.1/crates/typst-library/src/model/footnote.rs#L1454-L1466),
[footnote documentation](https://typst.app/docs/reference/model/footnote/),
and [text-size documentation](https://typst.app/docs/reference/text/text).

## Examples

The examples in `tests/modules/footnotes/` cover multiple notes in one footer,
continuous numbering across headings, 12 pt and 10 pt page runs, integration
with the `links` module, and a 24 pt slide presentation. The default-layout, continuous-numbering, 24 pt slide, and link-compatibility
examples are compiled by the artifact suite; review the generated PDFs visually
for separator clearance and entry alignment.

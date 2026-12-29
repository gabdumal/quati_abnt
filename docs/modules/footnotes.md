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
styles Typst's native `#footnote[...]` elements while retaining sequential
numbering and the page-bottom footnote flow.

The formatter applies the following presentation:

- Sequential Arabic numbering throughout the document, including across
  first-level and lower-level headings. Numbering is not restarted at headings
  or page boundaries.
- A superscript call marker sized to `0.8em` relative to the text at the call
  location. Its size therefore follows the active text flow rather than using
  a fixed point size. A weak 0.05 em gap separates it from the preceding word
  without inserting an ordinary word space.
- Linked call and return markers. Their color follows the `links` module's
  configured link color when that module is enabled. The call is a hyperlink
  nested inside its superscript; the return marker is a hyperlink of its own.
  Without the `links` module, both inherit the surrounding text color.
- Continuation lines aligned with the first letter of the note text. The
  hanging indent is calculated from the rendered width of each superscript
  marker, so it also works when numbering reaches two or more digits.
- Each entry ends its own paragraph. Paragraph spacing is zero, so entries do
  not overlap and no additional vertical gap is introduced between them.
- A 20% separator and 1 em clearance between the document body and the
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
the shared `0.916667em` smaller-text factor. A custom entry show rule measures
the superscript marker and wraps each entry in its own explicit paragraph. The
measured marker width plus the weak gap sets the paragraph's hanging indent,
so continuation lines align with the first letter of the note text. Each entry
is composed independently and cannot run into the next note; paragraph spacing
remains zero. The return marker links to the call location, and each paragraph
remains in the footnote area's normal page flow. Revisit the compiler-specific
compensation and link behavior when upgrading Typst. See the
[Typst 0.15.1 footnote implementation](https://github.com/typst/typst/blob/v0.15.1/crates/typst-library/src/model/footnote.rs#L304-L310),
[footnote documentation](https://typst.app/docs/reference/model/footnote/),
and [text-size documentation](https://typst.app/docs/reference/text/text).

## Examples

The examples in `tests/modules/footnotes/` cover multiple notes in one footer,
continuous numbering across headings, 12 pt and 10 pt page runs, integration
with the `links` module, and a 24 pt slide presentation. The default-layout, continuous-numbering, 24 pt slide, and link-compatibility
examples are compiled by the artifact suite; review the generated PDFs visually
for separator clearance, marker alignment (including the two-digit marker),
proportional call-marker size, configured link colors in both module declaration
orders, and the absence of overlap or extra spacing between entries. The
slide fixture installs `links` after `footnotes` with a contrasting link color,
while the compatibility fixture installs them in the opposite order.

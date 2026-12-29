# Quotes module

The `quotes` module formats direct quotations according to NBR 10520:2023
§7.1. Short quotations remain inline and use Typst's native quotation marks.
Block quotations receive the shared long-quotation layout.

## Public API

The module exports only `configure`:

```typst
#show: quati-abnt.quotes.configure()
```

`configure()` takes no arguments and returns a document transformation. Both
`article` and `academic_work` apply it automatically through their shared
profile template. Custom documents can apply it independently.

## Short quotations

Use Typst's native `quote` element without `block: true` for a direct quotation
of up to three lines:

```typst
A short quotation: #quote[Quoted words appear inline.]
```

Typst supplies the inline quotation marks according to the document language.
For a quotation inside another quotation, the quoted passage must use single
quotation marks as required by §7.1. The author must decide whether the
quotation occupies up to three lines; line wrapping is not automatically
converted into a block quotation.

## Long quotations

For a direct quotation longer than three lines, set `block: true`:

```typst
#quote(block: true, attribution: [(Author, 2023, p. 12).])[
  The quoted passage goes here. The package formats it as a block with a
  standardized left indent, smaller type, single line spacing, and no enclosing
  quotation marks.
]
```

The formatter uses a 4 cm left indent, as recommended by §7.1.1, a smaller
font than the surrounding text, and single line spacing. The font size is
reduced relative to the text flow, but the simple line-leading value is
calculated from the original flow size (for example, 12 pt), not from the
smaller quotation font. The margins above and below the block use the same
simple-leading value derived from that common text size (6 pt for a 12 pt
flow). These block margins take precedence over the article profile's ordinary
paragraph spacing at paragraph/block boundaries. At a heading boundary,
Typst's block-spacing collapse preserves the larger heading margin (for
example, the margin based on a 13 pt heading: 19.5 pt).

The attribution remains part of the block; include the appropriate source
citation in it or in the surrounding sentence.

## Relationship to epigraphs

The academic-work epigraph component directly invokes the same formatter for
its supplied body. Its `indent` and `smaller_text` options therefore affect the
actual epigraph content without requiring the caller to wrap it in a Typst
`quote` element.

Standalone examples for manual compilation and visual review are in
`tests/modules/quotes/`. The article-profile spacing example is also compiled
by the artifact suite. Review its PDF to inspect the margins around a block
quotation after ordinary text and immediately after a larger heading.

The formatter controls presentation only. It does not infer the source, add
locators, or validate the punctuation and source information required by
§§7.1.2–7.1.7. Those remain the responsibility of the document author and
citation/bibliography workflow.

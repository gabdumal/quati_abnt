# Quotes module

The `quotes` module formats direct quotations according to NBR 10520:2023
§7.1. Short quotations remain inline and use Typst's native quotation marks.
Block quotations receive the shared long-quotation layout.

## Public API

The module exports only `configure`:

```typst
#show: quati-abnt.quotes.configure()
```

`configure` takes no parameters and returns a document transformation. Both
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
font than the surrounding text, and single line spacing. It does not add
quotation marks around the block. The attribution remains part of the block;
include the appropriate source citation in it or in the surrounding sentence.

## Relationship to epigraphs

The academic-work epigraph component reuses the same long-quotation formatter
where its presentation calls for block formatting. Its component-level options
remain available for the epigraph layout; ordinary profile quotations use the
normative defaults above.

Standalone examples for manual compilation and visual review are in
`tests/modules/quotes/`. They complement the article and academic-work artifact
builds; the module examples are not automatically compiled by the artifact
runner.

The formatter controls presentation only. It does not infer the source, add
locators, or validate the punctuation and source information required by
§§7.1.2–7.1.7. Those remain the responsibility of the document author and
citation/bibliography workflow.

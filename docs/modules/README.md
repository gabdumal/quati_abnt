# Reusable modules

The feature modules can be used without the `article` or `academic_work`
template. Each `configure` function returns a document transformer or a set of
constructors; apply the returned transformer with a Typst `show` rule where
shown below.

## Bibliography

The bibliography module provides author–date citations and a reference list.
Numeric citations and numeric reference ordering are not supported.

```typst
#let (apply_bibliography_to_document, cite_in_prose) =
  quati-abnt.bibliography.configure(title: "References")
#show: apply_bibliography_to_document

#cite(<source_key>)
#cite_in_prose(<source_key>, supplement_of_citation: [p. 12])
#bibliography("references.bib")
```

`title` is optional. `cite_in_prose` takes one Typst label as its first
argument, matching native `#cite`; do not pass a string or an array of keys.
Its optional named arguments are `supplement_of_citation` and
`title_of_authorless_citation`. Supply the latter when a narrative citation
needs a title because the pinned Hayagriva version does not apply the CSL title
substitute in that citation path.

**Known limitation:** the Hayagriva version embedded in Typst 0.15.1 can
truncate reference author lists when different works share a first-author
surname and publication year. CSL alone cannot reliably correct this defect.
Reference-list formatting remains provisional and needs systematic checking
against NBR 6023:2025.

## Editorial notes

Editorial notes provide comments for authors and collaborators. They are
separate from explanatory footnotes and can be hidden in a final document.

```typst
#let notes = quati-abnt.editorial_notes.configure(
  font_family: "Liberation Sans",
  visible: true,
)

#notes.editorial_note[Review this passage.]
#notes.todo_note[Check the source before publication.]
```

`font_family` optionally changes only the note typeface; omit it or set it to
`none` to inherit the surrounding font. The module does not set font size or
paragraph spacing. `visible: false` suppresses configured notes. Every call
to `configure` returns an independent set of constructors, including
`create_note_for_status`, `todo_note`, `progress_note`, `done_note`,
`open_discussion_note`, and `closed_discussion_note`.

## Footnotes

The footnotes module formats native Typst footnotes as explanatory notes at the
bottom of the page:

```typst
#show: quati-abnt.footnotes.configure()
```

Numbering is continuous through headings and pages. Restarting numbering at
headings is unsupported. The module does not provide reference notes, margin
notes, or endnotes. Article-author annotations use a separate prefatory
sequence.

Footnote entry sizing is proportional to the active text flow. Establish the
flow's base text size before page content; the module does not assume the
ABNT 12 pt default. Typst 0.15.1 applies an intrinsic 0.85em scale to footnote
entries, which the module compensates for before applying the shared smaller
text size.

## Links

The links module colors hyperlinks, citations, cross-references, and footnote
markers. It can be configured independently:

```typst
#show: quati-abnt.links.configure()
#show: quati-abnt.links.configure(color: blue)
```

The default color is `quati-abnt.links.style.color_of_hyperlinks`. Configure
`links` before `footnotes` so the footnote call marker receives the selected
color:

```typst
#show: quati-abnt.links.configure(color: blue)
#show: quati-abnt.footnotes.configure()
```

This declaration order is a current integration constraint.

## Quotes

The quotes module formats inline and block quotations. Inline quotations use
Typst's native `quote` rendering; block quotations use the shared formatter.
The academic-work epigraph component reuses this formatter.

```typst
#show: quati-abnt.quotes.configure()

#quote[An inline quotation.]
#quote(block: true)[A longer quotation.]
```

The author selects the block form; the module does not infer quotation length
from the rendered line count. Attribution and source information remain the
author's responsibility.

## Shared components

The `common` namespace also exposes reusable components for figures, tables,
equations, titles, language-aware text, glossary entries, appendices, and
annexes. These helpers do not apply the complete article or academic-work
profile. Consult their exported names in `src/common/components/lib.typ` and
validate the resulting document against the target standard and institution.

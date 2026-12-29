# Footnotes module

The `footnotes` module formats native Typst footnotes as explanatory notes.
It supports notes placed at the bottom of the page. It does not implement
reference notes (NBR 10520:2023 §8.1), notes in the page margins, or endnotes.
The package uses the author–date citation system; numeric citations are outside
its scope.

## Public API

The module exports only `configure`. Call it before document content:

```typst
#show: quati-abnt.footnotes.configure(
  restart_numbering_at_first_level_heading: true,
)
```

`configure` returns a document transformation and accepts the following named
option:

- `restart_numbering_at_first_level_heading`: whether to restart explanatory-note
  numbering at every first-level heading. Defaults to `false`.

Use Typst's native `#footnote[...]` element to add an explanatory note.

The formatter applies the following presentation to native footnote entries:

- Sequential numbering using Typst's footnote counter; the default is Arabic
  numerals and numbering is never restarted on each page. When
  `restart_numbering_at_first_level_heading` is `true`, the counter restarts
  immediately before each level-one heading, including unnumbered level-one
  headings. Lower-level headings do not reset it. The module styles native
  footnote markers, so profile components can
  retain a deliberate alternate marker such as the article author-note asterisk.
- A superscript marker linked to its entry.
- Continuation lines aligned below the first letter of the note text.
- No vertical gap between consecutive note entries.
- A 5 cm separator and clearance above the footnote area.
- Smaller text and single line spacing, inherited proportionally from the
  surrounding text flow.

NBR 10520:2023 §8.2 specifies sequential Arabic numbering and does not permit
restarting on each page. The academic-work profile enables restarting at each
first-level heading.
The article profile keeps a continuous document-wide sequence. A custom
document can choose either behavior through the configuration option.

The smaller font size uses `font_size_for_smaller_text` from the shared style
module. That value is expressed in `em`, so its absolute size is derived from
the text size of the containing flow. The module does not read the document's
base font size through `state`, and it does not assume a 12 pt document.

Typst lays out footnote entries using the styles of their containing content
flow. Establish the text size before page content; a locally scoped
`set text(size: ...)` where `#footnote` is called may not apply to the entry at
the bottom of the page. Footnote-entry styles must also be uniform within a
page run, so use an explicit page break when the next run needs a different base
text size.

The pinned Typst 0.15.1 implementation applies `text(size: 0.85em)` to every
footnote entry before the custom show rule. The module compensates for this
before applying the shared `0.916667em` smaller-text factor. Revisit this
compiler-specific compensation when upgrading Typst. See the [Typst 0.15.1
footnote implementation](https://github.com/typst/typst/blob/v0.15.1/crates/typst-library/src/model/footnote.rs#L1454-L1466),
[footnote documentation](https://typst.app/docs/reference/model/footnote/),
and [text-size documentation](https://typst.app/docs/reference/text/text).

## Examples

The manual examples in `tests/modules/footnotes/` cover 12 pt and 10 pt page
runs, integration with the `links` module, a 24 pt slide presentation, and both
numbering policies. Compile and review them manually; the artifact runner
compiles the real article and academic-work templates as part of its suite.

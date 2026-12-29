# Typography spacing investigation

**Status: investigation required.** Do not revise the shared spacing constants or
heading, quotation, and footnote spacing as part of an unrelated module change.
The results of this investigation will affect all three areas.

## Normative requirements to reconcile

The main academic-work requirements are in ABNT NBR 14724:2024 §5.2:

- Main text uses 1.5 line spacing.
- Direct quotations longer than three lines and footnotes use single line
  spacing and a smaller, uniform font.
- Section titles and subsections are separated from the text before and after
  them by 1.5 line spacing (§5.2.2).
- Footnotes have a 5 cm rule, single spacing, continuation lines aligned below
  the first letter of the note, no space between notes, and smaller type
  (§5.2.1).

NBR 10520:2023 §7.1.1 also governs long direct quotations. Its presentation is
implemented by the `quotes` module; the interaction with the document's normal
paragraph and block spacing still needs visual measurement.

## Typst layout model

The Typst properties currently used by the project do not all represent the
same kind of spacing:

- `par.leading` is the gap between the bottom edge of one line and the top edge
  of the next. It is not, by itself, a baseline-to-baseline multiplier. The
  text top and bottom edges also affect the baseline distance.
- `par.spacing` is the gap between the last line of one paragraph and the first
  line of the next. It acts above and below paragraphs; adjacent paragraph
  spacing collapses to the larger value.
- `block.above` and `block.below` define the gaps between a block and its
  predecessor or successor. Block spacing takes precedence over paragraph
  spacing at that boundary. Between adjacent blocks, the larger of the previous
  block's `below` and the next block's `above` wins; they are not simply added.
- Relative lengths such as `em` are based on the active text size. A value
  expressed in `em` in a 13 pt heading therefore does not necessarily represent
  the same physical distance as the same value in a 12 pt paragraph.
- Explicit vertical content such as `v(...)` is separate from paragraph and
  block spacing and can add further distance.

These behaviors mean that the values named `spacing_of_one` and
`spacing_of_one_and_a_half` in `src/common/style.typ` must not be assumed to
produce exact single or 1.5 baseline-to-baseline distances merely because they
are numerically half of those factors in `em`.

The larger-heading hypothesis is plausible but not yet demonstrated. With 12 pt
body text and a heading near 13 pt, the same `em` coefficient resolves to a
larger physical length in the heading's formatting context. However, the gap
between the body and the heading is controlled by paragraph/block boundary
rules, not by a simple addition of the two neighboring line spacings. The
heading's `above` and `below` margins, adjacent paragraph spacing, explicit
`v(...)` elements, and glyph metrics all need to be included before concluding
which side is visually closer.

## Current implementation risks

1. `src/common/style.typ` sets both leading and paragraph spacing using
   relative `em` values derived from `1.0 / 2` and `1.5 / 2`. Verify whether
   those values produce the required baseline distances with the actual font
   metrics and all supported font-size choices.
2. `src/common/components/heading.typ` sets paragraph leading and spacing,
   then applies both explicit `v(...)` spacing and `block(above:, below:)`.
   Determine whether these mechanisms compound and whether they yield the
   required separation on both sides of each heading.
3. The larger-heading option uses a larger font instead of uppercase. When a
   heading is larger than the body text, check whether its relative leading and
   block margins make the gap above and below visually or physically
   asymmetric. Compare the 12 pt body / 13 pt heading case as well as the
   all-12 pt case.
4. `src/quotes/main.typ` sets paragraph leading and spacing inside a block and
   also sets `block.above` and `block.below`. Confirm which values govern the
   boundaries and the lines within the quotation.
5. `src/footnotes/main.typ` uses a separate `clearance` value for the footnote
   area, paragraph leading within each note, and a zero paragraph spacing. Make
   sure the measured line distances and note-to-note separation match the
   applicable requirements after Typst's built-in footnote-entry text scaling.

## Required investigation

Create small, controlled documents and compare the generated PDFs rather than
inferring line spacing from property names. At minimum, test:

- body sizes of 10 pt, 12 pt, and 24 pt;
- 12 pt body text with both 12 pt and larger (approximately 13 pt) headings;
- paragraphs adjacent to headings, long quotations, and footnotes;
- both default Liberation fonts and at least one alternate supported font;
- consecutive paragraphs, consecutive blocks, and explicit `v(...)` spacing.

Measure baseline-to-baseline distances and the visible gap between glyph bounds
in the PDF. Inspect page breaks and multi-line headings/blocks as well. Record
which Typst properties control each measured distance, then adjust the shared
spacing model and add artifact assertions only after the intended interpretation
of the ABNT requirements has been established.

Until this investigation is complete, treat exact line-spacing conformance as
unverified. The current `leading`, `spacing`, and block-margin values are
implementation choices, not a demonstrated proof of the ABNT measurements.

## Source-level review: `v(...)` and `block(...)`

A source inventory of the current Typst files finds four explicit `#block(...)`
calls and fifteen `v(...)` calls. This is a small enough set to review
individually, but the count alone does not show that any use is unnecessary.

The explicit blocks currently appear in:

- `src/common/components/heading.typ`: heading layout and its numbered grid;
- `src/common/components/supplementary_material.typ`: supplementary-material
  layout;
- `src/common/components/figure.typ`: figure description/source grouping;
- `src/academic_work/components/examiner.typ`: examiner/signature layout.

The explicit vertical spacers currently appear in article opening and abstract
components, heading and figure components, and academic-work cover, title-page,
and approval-page components.

Do not replace `block` with `v`, or `v` with `block` mechanically. A block can
provide breakability, grouping, width, alignment, or a layout boundary; a
vertical spacer only inserts space. Review each call against its surrounding
layout and PDF behavior. In particular, revisit the heading's combination of
`v(...)` and `block(above:, below:)` first. Until measured artifact comparisons
are available, retain existing layout behavior rather than making a broad
source-only refactor.

## Paragraph-style overrides in examples and fixtures

A standalone module example should not introduce `par.leading`, `par.spacing`, or
`par.first-line-indent` unless the module is expected to preserve, inherit, or
restore that property. A decorative or unrelated override changes the page being
inspected without testing the module. In particular, the footnote examples now
leave paragraph layout at its defaults: they test note numbering, links, and
proportional note text in 12 pt, 10 pt, and 24 pt content flows, not body
paragraph spacing. The 24 pt slide example keeps its non-ABNT text size because
that is the integration case under test.

The remaining explicit paragraph styles in manual module examples are
intentional test contexts:

- `tests/modules/editorial_notes/defaults.typ` checks that an editorial note
  inherits the surrounding paragraph indent and spacing.
- `tests/modules/editorial_notes/font_family.typ` checks that changing a note's
  font family does not discard the surrounding paragraph indent and spacing.
  The values in these two fixtures are synthetic context values, not ABNT
  formatting recommendations.
- `tests/modules/quotes/defaults.typ` gives the document a deliberately distinct
  indent, a 0.75em leading, and a 1.5em paragraph spacing so the long-quotation
  formatter's changes to those properties can be checked for containment; the
  following paragraph should return to the original context. These values are
  test data, not normative values.
- `tests/fixtures/api/quotes_and_explanatory_notes.typ` is an automated
  integration fixture for quotes, explanatory notes, and links. Its explicit
  paragraph style (0.75em leading and 1.5em paragraph spacing) likewise tests
  that a long quotation does not affect the surrounding text flow.

The `epigraph_style`, editorial-note composition, and editorial-note visibility
examples do not exercise paragraph-style inheritance or restoration, so their
extraneous paragraph overrides have been removed. Keep production `set par`
expressions in components where they implement the component's own layout; do
not copy those component-level settings into unrelated examples.

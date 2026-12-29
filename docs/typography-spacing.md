# Typography and vertical spacing

This document records the shared spacing model used by the templates and
components. The design separates line leading, paragraph spacing, and margins
around block-level content. They are different Typst layout properties and
must not be used interchangeably.

## Typst layout model

- `par.leading` is the gap between the bottom of one line box and the top of
  the next. Font metrics also contribute to the baseline-to-baseline distance.
- `par.spacing` is the gap between adjacent paragraphs. It acts on both sides
  and collapses to the larger value between adjacent paragraphs.
- `block.above` and `block.below` control the margins around block content. At
  paragraph/block boundaries, the block margin takes precedence over paragraph
  spacing. Between adjacent blocks, the larger of the previous block's lower
  margin and the next block's upper margin wins.
- Explicit vertical content such as `v(...)` is independent of these margins
  and should be reserved for layout that genuinely needs a fixed or fractional
  vertical spacer.

The factors in `src/common/style.typ` are spacing coefficients used by the
package; they are not a claim that the same `em` value produces an exact
baseline-to-baseline multiple in every font. `scale_for_larger_text`
and `scale_for_smaller_text` keep size changes explicit and allow
components to resolve physical dimensions against the current text flow.

## Running paragraphs

The common template sets first-line indentation, 0.75 em line leading, and
1.5 em spacing between ordinary paragraphs. The line-leading value is smaller
than the paragraph gap. Components that define their own compact text flow
(captions, notes, tables, and headings) explicitly set paragraph spacing to
zero; bibliography entries use their own single-line inter-entry gap.

## Headings

Each heading is a single block with one upper and one lower margin of 1.5 em,
based on the heading's actual font size. A 13 pt heading therefore receives a
19.5 pt margin, larger than the margin for a 12 pt heading. The formatter no
longer adds a separate `v(...)` spacer or a second set of margins around that
block. Outline entries reuse the heading typography but retain their own
smaller entry spacing.

## Block quotations and epigraphs

A long quotation is a breakable block. Its type size is reduced relative to the
surrounding flow, but its simple line leading is calculated from the original
flow size. With a 12 pt body, the simple leading inside the quotation uses 6 pt
(half of the 12 pt flow size), not half of the reduced quotation font. The
quote block's `above` and `below` margins are `auto`, so they inherit the
surrounding paragraph spacing: 18 pt for the article profile's 1.5 em
paragraph gap. When a quotation follows a larger heading, block-margin
collapse preserves the heading's larger lower margin (for example, 19.5 pt for
a 13 pt heading).

The epigraph component calls this same formatter directly on its supplied
content; it does not need a native `quote` element or a separate spacing rule.

`tests/modules/quotes/article_profile_spacing.typ` is an artifact fixture. Its
PDF should be reviewed for spacing after a regular paragraph, after a quote
block, and directly below a larger heading.

## Footnotes

Footnote entries retain Typst's page-bottom flow, separator, clearance, and
page splitting. The package renders each entry as a single paragraph with a
hanging indent measured from the actual superscript marker width plus its small
inline gap. This keeps continuation lines aligned with the first letter of the
note text, including when the note number has multiple digits. Consecutive
entries receive no extra vertical gap. Both call and return markers remain
black and clickable; ordinary hyperlinks, citations, and references can still
use the configured link color.

Typst 0.15.1 applies a built-in `0.85em` scale to `footnote.entry`; the module
compensates for that scale before applying the shared smaller-text size. The
compensation and custom return-link behavior are compiler-specific and must be
revisited when the pinned Typst version changes.

## Other components

Captions, figure information, table cells, nature statements, and cataloging
text use their designated line leading with zero paragraph spacing. Their
structural separation is handled by the surrounding component blocks. Figure
spacing uses block margins rather than a pair of explicit vertical spacers.
The bibliography intentionally retains single leading and a separate
paragraph gap between reference entries.

Fractional `v(...)` spacers remain in cover, title-page, and approval-page
layouts where they distribute content within a page. They are page-composition
tools rather than substitutes for heading, paragraph, or component spacing.

## Verification

The selected quote-profile and footnote-layout examples are registered with the
artifact runner. The artifact suite must be compiled with the pinned Typst
version and reviewed visually after changes to these rules. A non-empty PDF
check alone does not establish correct vertical measurements or absence of
visual overlap.

## Example design

Standalone module examples should inherit their normal styles from the profile
under test. Add explicit `par.leading`, `par.spacing`, or
`par.first-line-indent` only when the example deliberately verifies inheritance,
isolation, or restoration of that property. Profile integration fixtures should
use the actual profile rather than manually copying its style values.

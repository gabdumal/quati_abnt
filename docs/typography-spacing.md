# Typography and vertical spacing

The templates keep line leading, paragraph spacing, and block margins
separate. They control different parts of the vertical layout and are not
interchangeable.

## Running text

Ordinary paragraphs have no additional paragraph gap (`par.spacing: 0pt`);
first-line indentation distinguishes them. The academic-work profile uses 1.5
line spacing, while the article profile uses simple line spacing. This follows
the different scopes of NBR 14724:2024 and NBR 6022:2018.

## Headings and quotations

Headings have block margins based on their own text size. A larger heading
therefore keeps a larger margin below it. Long quotations use simple line
spacing based on the surrounding text size, not on the reduced quotation font.
Their upper and lower block margins are twice the active paragraph leading: a
12 pt academic-work flow receives a larger margin than a 12 pt article flow.
When a quotation follows a heading, Typst's adjacent-block spacing keeps the
larger heading margin.

## Compact components

Footnotes, references, figure information, table cells, and other compact
components use their own leading and paragraph spacing. Figure captions inherit
the active profile leading. Their separation from surrounding content is
handled by component block margins. The bibliography retains its
separate gap between reference entries.

Fractional `v(...)` spacers are reserved for page composition, such as
distributing content on cover and preliminary pages. They are not substitutes
for paragraph or block spacing.

## Examples

The profile fixtures in `tests/modules/quotes/` and `tests/modules/footnotes/`
are compiled by the artifact suite. Review the PDFs after changes to typography;
a successful build alone does not establish correct spacing or absence of
visual overlap.

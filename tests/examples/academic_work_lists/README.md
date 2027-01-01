# Academic-work pre-textual lists

This regression example verifies that figure and table list pages are only
included when their corresponding Typst outline contains an eligible element.
The example contains numbered figures and tables with `outlined: false`, plus
figures without captions or numbering; neither list should be emitted.

The regular academic-work template smoke test covers populated lists, including
figures of multiple kinds and numbered tables. Inspect both PDFs after changes
to list selection or pre-textual pagination.

`outline_grid.typ` exercises the contents-list layout with numbered headings at
levels one through five, a long title that must wrap, and an unnumbered
post-textual heading. Its PDF should show one shared title column, no first-line
indent inside either grid cell, and title continuations aligned with the title
text rather than the section indicators.

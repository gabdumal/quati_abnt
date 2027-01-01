# Academic-work pre-textual lists

`no_outlined_entries.typ` illustrates the behavior of figure and table lists
when the document contains numbered elements with `outlined: false`, as well
as figures without captions or numbering.

`outline_grid.typ` illustrates the contents-list layout with numbered headings
at levels one through five, a long title that wraps, and an unnumbered
post-textual heading. Its PDF can be inspected for the shared title column,
first-line indentation, and continuation alignment.

Compile either example manually from the repository root with Typst, for
example:

```bash
typst compile --root . tests/examples/academic_work_lists/outline_grid.typ .build/outline_grid.pdf
```

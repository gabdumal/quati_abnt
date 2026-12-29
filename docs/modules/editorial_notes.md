# Editorial notes module

The `editorial_notes` module provides annotations for authors and collaborators.
These notes are separate from explanatory footnotes and can be hidden in the
final document.

```typst
#let (editorial_note, todo_note) = quati-abnt.editorial_notes.configure(
  font_family: "Liberation Sans",
  display: true,
)

#editorial_note[Review this passage.]
#todo_note[Check the source before publication.]
```

`font_family` is optional and changes only the note typeface. Set `display: false`
to suppress configured editorial notes. Each call to `configure` returns an
independent set of note constructors.

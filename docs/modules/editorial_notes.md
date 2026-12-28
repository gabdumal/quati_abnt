# Editorial Notes module. Módulo de notas editoriais

The `editorial_notes` module provides annotations for document authors and
collaborators. These notes are distinct from footnotes and can be suppressed
when preparing a final or print version.

## Public API

The module exports **only** `configure`. Calling it returns a dictionary of
note constructors configured with the supplied typography and visibility:

```typst
#import "@preview/quati-abnt:0.3.0" as quati_abnt

#let (
  editorial_note,
  create_status_note,
  todo_note,
  progress_note,
  done_note,
  open_discussion_note,
  closed_discussion_note,
) = quati_abnt.editorial_notes.configure(
  font_family: "Liberation Sans",
  display: true,
)

#editorial_note[Review this passage.]
#todo_note[Check the source before publication.]
```

Typst supports destructuring dictionaries in `let` bindings. This is the
recommended way to bind the returned functions. A dictionary field containing
a function cannot be invoked as `configured.editorial_note(...)`; Typst
reserves that call syntax for methods. Destructure the function, or explicitly
parenthesize a field access when calling it.

## Configuration

`configure` accepts these named parameters directly:

| Parameter | Default | Description |
| --- | --- | --- |
| `font_family` | `none` | Optional font-family string or non-empty array of font-family strings. When omitted, the note inherits the font family from its surrounding context. |
| `display` | `true` | Whether configured notes render. Set to `false` to suppress editorial notes in the final/print output. |

No note-specific font size, paragraph spacing, indentation, leading, or other
text properties are set. Notes inherit those properties from the context in
which they appear. When `font_family` is supplied, it changes only the typeface
inside the note; the surrounding context and inherited size remain unchanged.
The font override is a set-if rule at the beginning of the note's content scope,
so it applies to the note's prefixes and body without affecting content outside
the note. In Typst, placing `set text(...)` inside a separate `if { ... }` block
would limit the rule to that conditional block instead of the following note
content.

Unknown named parameters and invalid values are rejected. `font_family` must
be a supported font-family value, and `display` must be boolean.

## Independent configurations

Each call returns an independent set of functions. Dictionary destructuring
can rename the same returned field to different local identifiers:

```typst
#let (editorial_note: sans_note) = quati_abnt.editorial_notes.configure(
  font_family: "Liberation Sans",
)
#let (editorial_note: mono_note) = quati_abnt.editorial_notes.configure(
  font_family: "Liberation Mono",
)

#sans_note[Sans-serif editorial note.]
#mono_note[Monospaced editorial note.]
```

The returned constructors are `editorial_note`, `create_status_note`,
`todo_note`, `progress_note`, `done_note`, `open_discussion_note`, and
`closed_discussion_note`. `editorial_note` accepts `fill`, `prefixes`, and
`stroke`, followed by its content block. Each prefix is a dictionary with
required `body` content and optional `fill` and `stroke` values.

The status helpers use their own label, fill, and stroke defaults. Caller-
provided prefixes are retained before the status label. `create_status_note`
allows defining additional status-note variants.

## Verification examples

The standalone documents in [`tests/modules/editorial_notes/`](../../tests/modules/editorial_notes/)
cover default inheritance, independent font-family overrides, visibility, and
composition. The artifact runner compiles each document and inspects the
rendered PDFs for visible/hidden text and embedded font-family names. API
validation failures are in `tests/fixtures/invalid_api/`; their compiler
diagnostic artifacts are inspected separately.
